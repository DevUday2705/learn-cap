sap.ui.define(['sap/fe/test/ObjectPage'], function(ObjectPage) {
    'use strict';

    var CustomPageDefinitions = {
        actions: {},
        assertions: {}
    };

    return new ObjectPage(
        {
            appId: 'com.purchase.requests.managepo',
            componentId: 'PurchaseRequisitionsObjectPage',
            contextPath: '/PurchaseRequisitions'
        },
        CustomPageDefinitions
    );
});