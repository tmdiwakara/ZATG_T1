@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Profit Center-Customer Correspond'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_CUST_PROFIT_CENTER
  as select from I_OperationalAcctgDocItem as I_AcctDocItem
{
  key CompanyCode,
  key AccountingDocument,
  key FiscalYear,
  key AccountingDocumentItem,
      ProfitCenter,
      I_AcctDocItem._ProfitCenterText[ Language = $session.system_language ].ProfitCenterName
}
where
      ProfitCenter <> ' '
  and ProfitCenter is not null
