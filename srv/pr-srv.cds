using com.pr.approval as db from '../db/data-models';

service PRService {

    entity CostCenters as projection on db.CostCenters where isActive = true;

    entity Vendors as projection on db.Vendors;

    @restrict: [
        {grant: ['CREATE', 'READ'],to: 'Initiator'},
        {grant: ['READ','UPDATE'], to: 'Initiator', where: 'initiatorId = $user'},
        {grant: ['READ','UPDATE'], to: 'Approver1', where: 'assignedAP1ID = $user'},
        {grant: ['READ','UPDATE'], to: 'Approver2', where: 'assignedAP2ID = $user'},
        {grant: ['READ','UPDATE'], to: 'InputProvider1', where: 'assignedIPId = $user'},
        {grant: ['READ','UPDATE'], to: 'InputProvider2', where: 'assignedIPId = $user'}
    ]
    entity PurchaseRequisitions as
        projection on db.PurchaseRequisition {
            *,
            items,
            attachments,
            approvalHistory,
            comments
        }

    entity PRLineItems          as projection on db.PRLineItems;
    entity attachments          as projection on db.PRAttachments;
    entity PRApprovalLog        as projection on db.PRApprovalLog;
    entity PRComments           as projection on db.PRComments;
}
