@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Reserved Qty for Material Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_MATDOC_CUST_QTY
  as select from Z_I_PTP_STK_CUST_QTY
{
  key Material,
  key Plant,
      DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( CUSTOMER_RESV_QTY ) as CUSTOMER_RESV_QTY
}
group by
  Material,
  Plant,
  DeliveryQuantityUnit
