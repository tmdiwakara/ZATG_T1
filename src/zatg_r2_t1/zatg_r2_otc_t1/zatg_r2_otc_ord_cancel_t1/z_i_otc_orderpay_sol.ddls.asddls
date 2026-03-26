@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales order level Order payment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORDERPAY_SOL
  as select from Z_I_OTC_ORDER_PAYMENT
{
  key SalesOrder,
      max(FiDocnumber) as FiDocnumber
}
group by
  SalesOrder
