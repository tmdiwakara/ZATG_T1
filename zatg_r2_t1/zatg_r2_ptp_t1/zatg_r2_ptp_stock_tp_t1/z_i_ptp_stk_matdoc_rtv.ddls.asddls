@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTV Quantity for Material Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_MATDOC_RTV
  as select from Z_I_PTP_STK_RTV_QTY
{
  key Material,
  key Plant,
      DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( RTV_QTY ) as Rtv_Qty
}
group by
  Material,
  Plant,
  DeliveryQuantityUnit
