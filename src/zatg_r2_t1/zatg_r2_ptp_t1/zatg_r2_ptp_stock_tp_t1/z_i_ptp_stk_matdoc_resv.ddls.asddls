@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Reserved Qty for Material Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_MATDOC_RESV
  as select from Z_I_PTP_STK_RESRV
{
  key Material,
  key Plant,
      StoreVendor,
      DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( TSF_RESERVED_QTY ) as TSF_RESERVED_QTY
}
group by
  Material,
  Plant,
  StoreVendor,
  DeliveryQuantityUnit
