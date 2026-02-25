using {
    cuid,
    managed
} from '@sap/cds/common';

namespace com.pr.approval;

// Listed out all the possible statuses. created a type with possible values.
type PRStatus  : String(30) enum {
    DRAFT = 'DRAFT';
    PENDING_AP1 = 'PENDING_AP1';
    PENDING_AP2 = 'PENDING_AP2';
    INPUT_REQUESTED_BY_AP1 = 'INPUT_REQUESTED_BY_AP1';
    INPUT_REQUESTED_BY_AP2 = 'INPUT_REQUESTED_BY_AP2';
    SENT_BACK_BY_AP1 = 'SENT_BACK_BY_AP1';
    SENT_BACK_BY_AP2 = 'SENT_BACK_BY_AP2';
    APPROVED = 'APPROVED';
    REJECTED = 'REJECTED';
    CANCELLED = 'CANCELLED';
}

// Listed all the actions that there can be -
type PRAction  : String(30) enum {
    SUBMITTED = 'SUBMITTED';
    APPROVED = 'APPROVED';
    REJECTED = 'REJECTED';
    INPUT_REQUESTED = 'INPUT_REQUESTED';
    INPUT_PROVIDED = 'INPUT_PROVIDED';
    RESUBMITTED = 'RESUBMITTED';
    CANCELLED = 'CANCELLED'
}

type ActorRole : String(20) enum {
    INITIATOR = 'INITIATOR';
    INPUT_PROVIDER_1 = 'INPUT_PROVIDER_1';
    INPUT_PROVIDER_2 = 'INPUT_PROVIDER_2';
    AP1 = 'AP1';
    AP2 = 'AP2';
}

type Priority  : String(10) enum {
    LOW = 'LOW';
    MEDIUM = 'MEDIUM';
    HIGH = 'HIGH';
    URGENT = 'URGENT'
}

entity CostCenters {
    key code        : String(10);
        description : String(100);
        department  : String(20);
        isActive    : Boolean default true;
}

entity Vendors {
    key VendorId : String(10);
        name     : String(100);
        email    : String(100);
        category : String(50); // this could be IT, Office Supplies, Services etc.
        isActive : Boolean default true;
}

entity PurchaseRequisition : cuid, managed {
    // Identification
    prNumber         : String(20); // Gets Auto Generated - eg PR-00001;
    title            : String(50);
    description      : String(100);
    // Requestor / Ownership
    initiatorId       : String(100);
    initiatorName    : String(100);
    initiatorEmail   : String(100);
    // Classicification
    priority         : Priority default 'MEDIUM';
    category         : String(50);
    costCenter       : Association to CostCenters;
    vendor           : Association to Vendors;
    // Financials
    totalAmount      : Decimal(15, 2);
    currency         : String(3);
    // Dates
    requiredByDate   : Date;
    submittedAt      : Timestamp;
    // Workflow State
    status           : PRStatus;
    currentActorRole : ActorRole;
    currentActorId   : String(100);
    previousStatus   : PRStatus;
    // Approver Details - Could be dynamic or preset
    assignedAP1ID    : String(100);
    assignedAP1Name  : String(200);
    assignedAP2ID    : String(100);
    assignedAP2Name  : String(200);
    // Input providers - set these when user requests for Input
    assignedIPId     : String(100);
    assignedIPName   : String(200);
    assignedIPRole   : ActorRole;
    // Send back reason
    sendBackReason   : String(1000);
    // compositions
    items            : Composition of many PRLineItems
                           on items.pr = $self;
    attachments      : Composition of many PRAttachments
                           on attachments.pr = $self;
    approvalHistory  : Composition of many PRApprovalLog
                           on approvalHistory.pr = $self;
    comments         : Composition of many PRComments
                           on comments.pr = $self

}


entity PRLineItems : cuid {
    pr              : Association to PurchaseRequisition;
    lineNumber      : Integer;
    itemDescription : String(500);
    quantity        : Decimal(10, 2);
    uom             : String(6);
    unitPrice       : Decimal(13, 3);
    totalPrice      : Decimal(13, 3);
    currency        : String(10) default 'USD';
    vendor          : Association to Vendors;
    deliveryDate    : Date;
    notes           : String(500);
}

entity PRAttachments : cuid {
    pr             : Association to PurchaseRequisition;
    fileName       : String(244);
    mimeType       : String(100);
    fileSize       : Integer;
    url            : String(1000);
    uploadedBy     : String(100);
    uploadedByName : String(100);
    uploadedAt     : Timestamp;
    description    : String(500)
}

entity PRApprovalLog : cuid {
    pr             : Association to PurchaseRequisition;
    // Who did what;
    action         : PRAction;
    actorId        : String(100);
    actorName      : String(100);
    actorRole      : ActorRole;

    // State Transition snapshot;
    fromStatus     : PRStatus;
    toStatus       : PRStatus;

    // Optional Context;
    comment        : String(2000);
    assignedToId   : String(100);
    assignedToName : String(200);
    actionAt       : Timestamp;
}

entity PRComments : cuid, managed {
    pr            : Association to PurchaseRequisition;
    parentComment : Association to PRComments;
    authorId      : String(100);
    authorName    : String(200);
    commentText   : String(200);
    isInternal    : Boolean;
}
