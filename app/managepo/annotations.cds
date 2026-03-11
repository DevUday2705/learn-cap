using PRService as service from '../../srv/pr-srv';

annotate service.PurchaseRequisitions with @(

    UI.HeaderInfo            : {
        Title      : {Value: title},
        Description: {Value: prNumber}
    },

    UI.SelectionFields       : [
        category,
        status,
        currency,
        priority
    ],

    UI.LineItem              : [
        {
            Value: prNumber,
            Label: 'PR Number'
        },
        {
            Value: title,
            Label: 'Title'
        },
        {
            Value: status,
            Label: 'Status'
        },
        {
            Value: priority,
            Label: 'Priority'
        },
        {
            Value: currency,
            Label: 'Currency'
        },
        {
            Value: initiatorName,
            Label: 'Requested By'
        },
        {
            Value: category,
            Label: 'Category'
        },
        {
            Value: createdAt,
            Label: 'Created On'
        }
    ],

    UI.HeaderFacets          : [
        {
            $Type : 'UI.ReferenceFacet',
            Target: '@UI.DataPoint#Status'
        },
        {
            $Type : 'UI.ReferenceFacet',
            Target: '@UI.DataPoint#Priority'
        },
        {
            $Type : 'UI.ReferenceFacet',
            Target: '@UI.DataPoint#TotalAmount'
        }
    ],

    UI.DataPoint #Status     : {
        Value      : status,
        Title      : 'Status',
        Criticality: statusCriticality
    },

    UI.DataPoint #Priority   : {
        Value      : priority,
        Title      : 'Priority',
        Criticality: priorityCriticality
    },

    UI.DataPoint #TotalAmount: {
        Value: totalAmount,
        Title: 'Total Amount'
    },

    UI.Facets                : [
        {
            $Type : 'UI.CollectionFacet',
            ID    : 'GeneralInfo',
            Label : 'General Information',
            Facets: [{
                $Type : 'UI.ReferenceFacet',
                Target: '@UI.FieldGroup#General'
            }]
        },
        {
            $Type : 'UI.CollectionFacet',
            ID    : 'RequestDetails',
            Label : 'Request Details',
            Facets: [{
                $Type : 'UI.ReferenceFacet',
                Target: '@UI.FieldGroup#Details'
            }]
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'LineItems',
            Label : 'Line Items',
            Target: 'items/@UI.LineItem'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'ApprovalHistory',
            Label : 'Approval History',
            Target: 'approvalHistory/@UI.LineItem'
        }
    ],

    UI.FieldGroup #General   : {
        Label: 'General Information',
        Data : [
            {
                Value: prNumber,
                Label: 'PR Number'
            },
            {
                Value: title,
                Label: 'Title'
            },
            {
                Value: description,
                Label: 'Description'
            },
            {
                Value: status,
                Label: 'Status'
            },
            {
                Value: priority,
                Label: 'Priority'
            },
            {
                Value: category,
                Label: 'Category'
            }
        ]
    },

    UI.FieldGroup #Details   : {
        Label: 'Request Details',
        Data : [
            {
                Value: costCenter_code,
                Label: 'Cost Center'
            },
            {
                Value: vendor_VendorId,
                Label: 'Vendor'
            },
            {
                Value: totalAmount,
                Label: 'Total Amount'
            },
            {
                Value: currency,
                Label: 'Currency'
            },
            {
                Value: requiredByDate,
                Label: 'Required By'
            },
            {
                Value: initiatorName,
                Label: 'Requested By'
            },
            {
                Value: submittedAt,
                Label: 'Submitted At'
            }
        ]
    }
);

// ── Line Items sub table ──
annotate service.PRLineItems with @(UI.LineItem: [
    {
        Value: lineNumber,
        Label: 'Line #'
    },
    {
        Value: itemDescription,
        Label: 'Description'
    },
    {
        Value: quantity,
        Label: 'Qty'
    },
    {
        Value: uom,
        Label: 'UoM'
    },
    {
        Value: unitPrice,
        Label: 'Unit Price'
    },
    {
        Value: totalPrice,
        Label: 'Total Price'
    },
    {
        Value: currency,
        Label: 'Currency'
    },
    {
        Value: deliveryDate,
        Label: 'Delivery Date'
    }
]);

// ── Approval History sub table ──
annotate service.PRApprovalLog with @(UI.LineItem: [
    {
        Value: actionAt,
        Label: 'Date & Time'
    },
    {
        Value: action,
        Label: 'Action'
    },
    {
        Value: actorName,
        Label: 'Actor'
    },
    {
        Value: actorRole,
        Label: 'Role'
    },
    {
        Value: fromStatus,
        Label: 'From Status'
    },
    {
        Value: toStatus,
        Label: 'To Status'
    },
    {
        Value: comment,
        Label: 'Comment'
    }
]);

annotate service.PurchaseRequisitions with {
    // Server generated — never editable
    prNumber         @readonly;
    status           @readonly;
    currentActorRole @readonly;
    currentActorId   @readonly;
    previousStatus   @readonly;
    submittedAt      @readonly;
    initiatorId      @readonly;
    initiatorName    @readonly;
    initiatorEmail   @readonly;
    assignedAP1ID    @readonly;
    assignedAP1Name  @readonly;
    assignedAP2ID    @readonly;
    assignedAP2Name  @readonly;
    assignedIPId     @readonly;
    assignedIPName   @readonly;
    assignedIPRole   @readonly;
    sendBackReason   @readonly;
}

annotate service.PurchaseRequisitions with @(

    UI.Identification: [
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PRService.PurchaseRequisitions/submit',
            Label : 'Submit'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PRService.approve',
            Label : 'Approve'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PRService.reject',
            Label : 'Reject'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PRService.sendback',
            Label : 'Send Back'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PRService.requestInput',
            Label : 'Request Input'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'PRService.provideInput',
            Label : 'Provide Input'
        }
    ]
);