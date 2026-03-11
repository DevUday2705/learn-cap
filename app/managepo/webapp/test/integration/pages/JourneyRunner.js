sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"com/purchase/requests/managepo/test/integration/pages/PurchaseRequisitionsList",
	"com/purchase/requests/managepo/test/integration/pages/PurchaseRequisitionsObjectPage"
], function (JourneyRunner, PurchaseRequisitionsList, PurchaseRequisitionsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('com/purchase/requests/managepo') + '/test/flp.html#app-preview',
        pages: {
			onThePurchaseRequisitionsList: PurchaseRequisitionsList,
			onThePurchaseRequisitionsObjectPage: PurchaseRequisitionsObjectPage
        },
        async: true
    });

    return runner;
});

