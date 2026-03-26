@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Budget Exceeded Items count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_BUDGETEXCEEDEDCOUNT
  as select from I_PurchaseOrderItemAPI01
{
  key PurchaseOrder,
      count(distinct(PurchaseOrderItem)) as BudgetExceedCount
}
where
  ZZ1_WRNG_PDI is not initial
group by
  PurchaseOrder
