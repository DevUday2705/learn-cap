const cds = require("@sap/cds");
const { to } = require("@sap/cds/lib/srv/cds-connect");
const APPROVER1 = {
  id: "uday.kulkarni@sumodigitech.com",
  name: "Bob Smith",
  role: "Approver1",
};

const APPROVER2 = {
  id: "uday.kulkarni@sumodigitech.com",
  name: "Carol White",
  role: "Approver2",
};

const INPUT_PROVIDERS = {
  INPUT_PROVIDER1: { id: "uday.kulkarni@sumodigitech.com", name: "Dave Brown", role: "InputProvider1" },
  INPUT_PROVIDER2: { id: "uday.kulkarni@sumodigitech.com", name: "Eve Davis", role: "InputProvider2" },
};

async function writeLog(
  db,
  prId,
  {
    action,
    actorId,
    actorName,
    actorRole,
    fromStatus,
    toStatus,
    comment,
    assignedToId,
    assignedToName,
  },
) {
  const { PRApprovalLog } = db.entities("com.pr.approval");
  await db.run(
    INSERT.into(PRApprovalLog).entries({
      pr_ID: prId,
      action,
      actorId,
      actorName,
      actorRole,
      fromStatus,
      toStatus,
      comment: comment || null,
      assignedToId: assignedToId || null,
      assignedToName: assignedToName || null,
      actionAt: new Date().toISOString(),
    }),
  );
}

function generatePRNumber() {
  const year = new Date().getFullYear();
  const seq = Math.floor(Math.random() * 90000) + 10000; // replace with DB sequence later
  return `PR-${year}-${seq}`;
}

module.exports = cds.service.impl(async function () {
  const { PurchaseRequisitions } = this.entities;

  this.before("READ", PurchaseRequisitions, (req) => {

    const user = req.user;

    // Initiator → see only their PRs
    if (user.is("Initiator")) {
      req.query.where({ initiatorId: user.id });
    }

    // Approver1 → see AP1 requests
    if (user.is("Approver1")) {
      req.query.where({ status: "PENDING_AP1" });
    }

    // Approver2 → see AP2 requests
    if (user.is("Approver2")) {
      req.query.where({ status: "PENDING_AP2" });
    }

    // Input Providers
    if (user.is("InputProvider1") || user.is("InputProvider2")) {
      req.query.where({ assignedIPId: user.id });
    }

  });

  this.before("CREATE", PurchaseRequisitions, async (req) => {
    const user = req.user;

    req.data.prNumber = generatePRNumber();
    req.data.status = "DRAFT";
    req.data.initiatorId = user.id;
    req.data.initiatorName = user.attr?.displayName || user.id;
    req.data.initiatorEmail = user.attr?.email || "";

    // Hardcoded AP assignment
    req.data.assignedAP1ID = APPROVER1.id;
    req.data.assignedAP1Name = APPROVER1.name;
    req.data.assignedAP2ID = APPROVER2.id;
    req.data.assignedAP2Name = APPROVER2.name;
  });

  this.before("UPDATE", PurchaseRequisitions, async (req) => {
    let pr = await SELECT.one
      .from(PurchaseRequisitions)
      .where({ ID: req.params[0].ID });
    let editableStatus = ["DRAFT", "SENT_BACK_AP1", "SENT_BACK_AP2"];
    if (!editableStatus.includes(pr.status)) {
      return req.error(400, "This PR can not be edited now");
    }
  });

  this.on("submit", PurchaseRequisitions, async (req) => {
    const db = await cds.connect.to("db");
    const id = req.params[0].ID;
    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });
    const fromStatus = pr.status;
    const toStatus = "PENDING_AP1";
    await UPDATE(PurchaseRequisitions)
      .set({
        status: toStatus,
        currentActorRole: "Approver1",
        currentActorId: APPROVER1.id,
        submittedAt: new Date().toISOString(),
      })
      .where({ ID: id });

    await writeLog(db, id, {
      action: "SUBMITTED",
      actorId: req.user.id,
      actorName: req.user.attr?.displayName || req.user.id,
      actorRole: "Initiator",
      fromStatus,
      toStatus,
      assignedToId: APPROVER1.id,
      assignedToName: APPROVER1.name,
    });

    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });

  this.on("approve", PurchaseRequisitions, async (req) => {
    const db = await cds.connect.to("db");
    const id = req.params[0].ID;
    const comment = req.data.comment;
    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });

    if (!pr) return req.error(404, "Purchase Requisition Not Found");

    const user = req.user;
    const isAP1 = user.is("Approver1");
    const isAP2 = user.is("Approver2");

    let fromStatus, toStatus, actorRole, nextActorRole, nextActorId;

    if (isAP1 && pr.status == "PENDING_AP1") {
      fromStatus = "PENDING_AP1";
      toStatus = "PENDING_AP2";
      actorRole = "Approver1";
      nextActorRole = "Approver2";
      nextActorId = APPROVER2.id;
    } else if (isAP2 && pr.status === "PENDING_AP2") {
      fromStatus = "PENDING_AP2";
      toStatus = "APPROVED";
      actorRole = "Approver2";
      nextActorId = null;
      nextActorRole = null;
    } else {
      return req.error(
        400,
        `You are not authorized to approve this PR at current Stage ${pr.status}`,
      );
    }

    await UPDATE(PurchaseRequisitions)
      .set({
        status: toStatus,
        currentActorRole: nextActorRole,
        currentActorId: nextActorId,
      })
      .where({ ID: id });

    await writeLog(db, id, {
      action: "APPROVED",
      actorId: user.id,
      actorName: user.attr?.displayName || user.id,
      actorRole,
      fromStatus,
      toStatus,
      comment,
    });

    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });

  this.on("reject", PurchaseRequisitions, async (req) => {
    const db = await cds.connect.to("db");
    const id = req.params[0].ID;
    const comment = req.data.comment;
    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });
    if (!pr) return req.error(404, "Purchase requisition not found");

    const user = req.user;
    const isAP1 = user.is("Approver1");
    const isAP2 = user.is("Approver2");
    const isValidAP1 = isAP1 && pr.status === "PENDING_AP1";
    const isValidAP2 = isAP2 && pr.status === "PENDING_AP2";
    if (!isValidAP1 && !isValidAP2)
      return req.error(400, "You can not reject this PR");
    if (!comment)
      return req.error(400, "A reason is required while rejecting a PR");

    const fromStatus = pr.status;
    const actorRole = isValidAP1 ? "Approver1" : "Approver2";

    await UPDATE(PurchaseRequisitions)
      .set({
        status: "REJECTED",
        currentActorRole: null,
        actorName: user.attr?.displayName || user.id,
        actorRole,
        fromStatus,
        toStatus: "REJECTED",
        comment,
      })
      .where({ ID: id });

    await writeLog(db, id, {
      action: "REJECTED",
      actorId: user.id,
      actorName: user.attr?.displayName || user.id,
      actorRole,
      fromStatus,
      toStatus: "REJECTED",
      comment,
    });

    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });

  this.on("requestInput", PurchaseRequisitions, async (req) => {
    const db = await cds.connect.to("db");
    const id = req.params[0].ID;
    const { inputProviderRole, message } = req.data;

    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });

    if (!pr) return req.error(403, "Purcahse Request Not Found");
    if (!inputProviderRole)
      return req.error(400, "Input Provider Role is Required");
    if (!message) return req.error(400, "Send a message for Input Provider");

    const user = req.user;
    const isAP1 = user.is("Approver1");
    const isAP2 = user.is("Approver2");

    let fromStatus, toStatus, actorRole;
    if (isAP1 && pr.status === "PENDING_AP1") {
      fromStatus = "PENDING_AP1";
      toStatus = "INPUT_REQUESTED_AP1";
      actorRole = "Approver1";
    } else if (isAP2 && pr.status === "PENDING_AP2") {
      fromStatus = "PENDING_AP2";
      toStatus = "INPUT_REQUESTED_AP2";
      actorRole = "Approver2";
    } else {
      return req.error(400, "Can not proceed further with the request");
    }

    const ip = INPUT_PROVIDERS[inputProviderRole];
    if (!ip) return req.error(400, "Unknown input provider role");

    await UPDATE(PurchaseRequisitions)
      .set({
        status: toStatus,
        previousStatus: fromStatus,
        currentActorRole: ip.role,
        currentActorId: ip.id,
        assignedIPId: ip.id,
        assignedIPName: ip.name,
        assignedIPRole: inputProviderRole,
      })
      .where({ ID: id });

    await writeLog(db, id, {
      action: "INPUT_REQUESTED",
      actorId: user.id,
      actorName: user.attr.displayName || user.id,
      actorRole,
      fromStatus,
      toStatus,
      comment: message,
      assignedToId: ip.id,
      assignedToName: ip.name,
    });
    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });

  this.on("provideInput", PurchaseRequisitions, async (req) => {
    // collect all data.
    const db = await cds.connect.to("db");
    const id = req.params[0].ID;
    const inputText = req.data.inputText || "";
    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });
    // Add errors

    if (!pr) return req.error(404, "Request not found");
    if (!inputText) return req.error(400, "Input Text is required");

    const inputRequestedStatus = ["INPUT_REQESTED_AP1", "INPUT_REQUESTED_AP2"];

    if (!inputRequestedStatus.includes(pr.status)) {
      return req.error(400, "No input is requested for this PR");
    }

    if (pr.assignedIPId !== req.user.id) {
      return req.error(403, "You are not assigned input provider!");
    }

    // put request back to person where it came from
    const fromStatus = pr.status;
    const toStatus = pr.previousStatus;
    const user = req.user;
    const nextActorId =
      toStatus === "PENDING_AP1" ? APPROVER1.id : APPROVER2.id;
    const nextActorRole =
      toStatus === "PENDING_AP1" ? "Approver1" : "Approver2";
    const actorRole = pr.assignedIPRole;
    await UPDATE(PurchaseRequisitions)
      .set({
        status: toStatus,
        previousStatus: null,
        currentActorRole: nextActorRole,
        currentActorId: nextActorId,
        assignedIPId: null,
        assignedIPName: null,
        assignedIpRole: null,
      })
      .where({ ID: id });
    // update log

    await writeLog(db, id, {
      action: "INPUT_PROVIDED",
      actorId: user.id,
      actorName: user.attr.displayName || user.id,
      actorRole,
      fromStatus,
      toStatus,
      comment: inputText,
    });

    // return the request
    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });

  this.on("sendback", PurchaseRequisitions, async (req) => {
    let db = await cds.connect.to("db");
    let id = req.params[0].ID;
    const reason = req.data.reason;
    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });

    if (!pr) return req.error(404, "PR not found");
    if (!reason) return req.error(400, "Send back reason is mandatory");

    const user = req.user;
    const isAP1 = user.is("Approver1");
    const isAP2 = user.is("Approver2");

    let fromStatus, toStatus, actorRole;
    if (isAP1 && pr.status === "PENDING_AP1") {
      fromStatus = "PENDING_AP1";
      toStatus = "SENT_BACK_AP1";
      actorRole = "Approver1";
    } else if (isAP2 && pr.status === "PENDING_AP2") {
      fromStatus = "PENDING_AP2";
      toStatus = "SENT_BACK_AP2";
      actorRole = "Approver2";
    } else {
      return req.error("Can not send back this request");
    }
    await UPDATE(PurchaseRequisitions)
      .set({
        status: toStatus,
        currentActorRole: "Initiator",
        currentActorId: pr.initiatorId,
        sendBackReason: reason,
      })
      .where({ ID: id });
    await writeLog(db, id, {
      action: "SENT_BACK",
      actorId: user.id,
      actorName: user.attr.displayName || user.id,
      actorRole,
      fromStatus,
      toStatus,
      comment: reason,
    });
    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });
  this.on("resubmit", PurchaseRequisitions, async (req) => {
    const db = await cds.connect.to("db");
    const id = req.params[0].ID;
    const user = req.user;
    const pr = await SELECT.one.from(PurchaseRequisitions).where({ ID: id });
    if (!pr) return req.error(404, "PR request not found");

    const resubmittableStatus = ["SENT_BACK_AP1", "SENT_BACK_AP2"];
    if (!resubmittableStatus.includes(pr.status)) {
      return req.error(400, "Does not require a re-submit");
    }
    if (pr.initiatorId !== user.id) {
      return req.error(400, "Only initiator can re-submit the request");
    }
    const fromStatus = pr.status;
    const toStatus = "PENDING_AP1";

    await UPDATE(PurchaseRequisitions)
      .set({
        status: toStatus,
        currentActorRole: "Approver1",
        currentActorId: APPROVER1.id,
        sendBackReason: null,
      })
      .where({ ID: id });
    await writeLog(db, id, {
      action: "RESUBMITTED",
      actorId: req.user.id,
      actorNam: req.user.attr.displayName || req.user.id,
      actorRole: "Initiator",
      fromStatus,
      toStatus,
    });
    return SELECT.one.from(PurchaseRequisitions).where({ ID: id });
  });
});
