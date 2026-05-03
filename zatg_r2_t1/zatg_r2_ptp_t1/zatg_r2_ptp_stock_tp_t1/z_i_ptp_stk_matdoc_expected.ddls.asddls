@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Expected Qty for Material Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_STK_MATDOC_EXPECTED
  as select from Z_I_PTP_STK_EXPECTED
{
  key Material,
  key Plant,
      StoreVendor,
      DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum( TSF_EXPECTED_QTY ) as TSF_EXPECTED_QTY
}
group by
  Material,
  Plant,
  StoreVendor,
  DeliveryQuantityUnit
