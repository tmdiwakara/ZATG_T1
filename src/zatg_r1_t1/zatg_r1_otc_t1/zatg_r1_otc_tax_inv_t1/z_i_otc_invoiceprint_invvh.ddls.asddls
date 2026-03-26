@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Invoice Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #TRANSACTIONAL
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'BillingDocument'
}
@Search.searchable: true
define view entity Z_I_OTC_INVOICEPRINT_INVVH
  as select from I_BillingDocument
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @UI.lineItem: [{ position: 10 }]
      @UI.selectionField: [{ position: 10 }]
  key BillingDocument,

      @UI.lineItem: [{ position: 20 }]
      @UI.selectionField: [{ position: 20 }]
      @ObjectModel.text.element: [ 'SalesOrganizationName' ]
      @UI.textArrangement: #TEXT_FIRST
      @Consumption.valueHelpDefinition: [{ entity:{name: 'Z_I_OTC_SALESORGVH', element: 'SalesOrganization'}, useForValidation: true }]
      SalesOrganization,

      @UI.lineItem: [{ position: 30 }]
      @UI.selectionField: [{ position: 30 }]
      @Consumption.filter.selectionType: #INTERVAL
      BillingDocumentDate,

      @UI.lineItem: [{ position: 40 }]
      @UI.selectionField: [{ position: 40 }]
      @Consumption.valueHelpDefinition: [{ entity:{name: 'I_BILLINGDOCUMENTTYPESTDVH', element: 'BillingDocumentType'}, useForValidation: true }]
      BillingDocumentType,

      @UI.lineItem: [{ position: 50 }]
      @UI.selectionField: [{ position: 50 }]
      @ObjectModel.text.element: [ 'CustomerName' ]
      @UI.textArrangement: #TEXT_FIRST
      @Consumption.valueHelpDefinition: [{ entity:{name: 'I_CUSTOMER_VH', element: 'Customer'}, useForValidation: true }]
      PayerParty,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      @Consumption.filter.selectionType: #INTERVAL
      @UI.lineItem: [{ position: 100 }]
      @UI.selectionField: [{ position: 100 }]
      TotalNetAmount,

      @UI.hidden: true
      CompanyCode,

      @Consumption.filter.hidden: true
      @UI.hidden: true
      TransactionCurrency,

      @UI.hidden: true
      AccountingTransferStatus,

      @Consumption.hidden: true
      _SalesOrganization,

      @Semantics.text: true
      @Consumption.filter.hidden: true
      _SalesOrganization._Text[1:Language = $session.system_language].SalesOrganizationName,

      @Semantics.text: true
      @Consumption.filter.hidden: true
      _PayerParty.CustomerName,

      @Consumption.hidden: true
      _PayerParty
}
