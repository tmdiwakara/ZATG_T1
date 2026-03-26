@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing Document determination'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_BILLING_DOC_RET
  as select from I_SalesDocument            as vbkd
    inner join   I_BillingDocumentItemBasic as vbrp on vbkd.SalesDocument = vbrp.SalesDocument
{
  key vbrp.BillingDocument,
  key vbrp.BillingDocumentItem,
      vbrp.Material,
      vbkd.PurchaseOrderByCustomer as SalesOrder,
      vbrp.SalesDocumentItem       as SalesOrderItm,
      vbrp.SDDocumentCategory      as SubsequentDocumentCategory
}
