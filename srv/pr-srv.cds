using com.pr.approval as db from '../db/data-models';

service PRService {

    entity CostCenters          as projection on db.CostCenters
                                   where
                                       isActive = true;

    entity Vendors              as projection on db.Vendors;

            @restrict: [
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

        },
        {
            grant: [
                'READ',
                'CREATE',
                'UPDATE'
            ],
            to   : 'Initiator',

        },
        {
            grant: [
                'READ',
                'CREATE',
                'UPDATE',
                'provideInput'
            ],
            to   : [
                'InputProvider1',
                'InputProvider2'
            ],

        }
    ]
    entity PurchaseRequisitions as
        projection on db.PurchaseRequisition {
            *,
            case
                status
                when 'PENDING_AP1'
                     then 'Pending at AP1'
                when 'PENDING_AP2'
                     then 'Pending at AP2'
                when 'APPROVED'
                     then 'Approved'
                when 'REJECTED'
                     then 'Rejected'
                when 'DRAFT'
                     then 'Draft'
                else 'Unknown'
            end as statusText          : String,
            case
                status
                when 'PENDING_AP1'
                     then 2
                when 'PENDING_AP2'
                     then 2
                when 'INPUT_REQUESTED_AP1'
                     then 2
                when 'INPUT_REQUESTED_AP2'
                     then 2
                when 'SENT_BACK_AP1'
                     then 1
                when 'SENT_BACK_AP2'
                     then 1
                when 'REJECTED'
                     then 1
                when 'APPROVED'
                     then 3
                when 'DRAFT'
                     then 0
                when 'CANCELLED'
                     then 0
                else 0
            end as statusCriticality   : Integer,
            case
                priority
                when 'LOW'
                     then 2
                when 'MEDIUM'
                     then 1
                when 'HIGH'
                     then 3
                when 'URGENT'
                     then 0
                else 0
            end as priorityCriticality : Integer,
            items,
            attachments,
            approvalHistory,
            comments,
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
