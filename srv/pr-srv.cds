using com.pr.approval as db from '../db/data-models';

service PRService {

    entity CostCenters          as projection on db.CostCenters
                                   where
                                       isActive = true;

    entity Vendors              as projection on db.Vendors;

            @restrict: [
        {
            grant: [
                'CREATE',
                'READ',
                'submit',
                'UPDATE'
            ],
            to   : 'Initiator'
        },
        {
            grant: [
                'READ',
                'UPDATE'
            ],
            to   : 'Initiator',
            where: 'initiatorId = $user'
        },
        {
            grant: [
                'READ',
                'UPDATE',
                'approve',
                'reject',
                'requestInput',
                'sendback'
            ],
            to   : 'Approver1',
            where: 'assignedAP1ID = $user'
        },
        {
            grant: [
                'READ',
                'UPDATE',
                'approve',
                'reject',
                'requestInput',
                'sendback'
            ],
            to   : 'Approver2',
            where: 'assignedAP2ID = $user'
        },
        {
            grant: [
                'READ',
                'UPDATE',
                'provideInput'
            ],
            to   : 'InputProvider1',
            where: 'assignedIPId = $user'
        },
        {
            grant: [
                'READ',
                'UPDATE',
                'provideInput'
            ],
            to   : 'InputProvider2',
            where: 'assignedIPId = $user'
        }
    ]
    entity PurchaseRequisitions as
        projection on db.PurchaseRequisition {
            *,
            items,
            attachments,
            approvalHistory,
            comments
        }
        actions {
            @requires: 'Initiator'
            action submit()                                                 returns PurchaseRequisitions;
            @requires: [
                'Approver1',
                'Approver2'
            ]
            action approve()                                                returns PurchaseRequisitions;
            @requires: [
                'Approver1',
                'Approver2'
            ]
            action reject(comment: String)                                  returns PurchaseRequisitions;
            @requires: [
                'Approver1',
                'Approver2'
            ]
            action requestInput(message: String, inputProviderRole: String) returns PurchaseRequisitions;
            @requires: [
                'InputProvider1',
                'InputProvider2'
            ]
            action provideInput(inputText: String)                          returns PurchaseRequisitions;
            @requires: [
                'Approver1',
                'Approver2'
            ]
            action sendback(reason: String)                                 returns PurchaseRequisitions;
        }

    entity PRLineItems          as projection on db.PRLineItems;
    entity attachments          as projection on db.PRAttachments;
    entity PRApprovalLog        as projection on db.PRApprovalLog;
    entity PRComments           as projection on db.PRComments;
}
