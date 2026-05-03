@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for quantity cal'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_OTC_DIGI_QUANTITY_CALC
  as select from Z_I_OTC_DIGI_QUANTITY_CALC
{
  Website,
  DigitalTradingLoc,
  PhysicalStockLoc,
  Material,
  uae             as UAE,
  kwt             as KWT,
  sar             as SAR,
  BlmOunassMono,
  BlmOunass,
  LastChangedDate,
  @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
  OrderQuantity   as Quantity,
  OrderQuantityUnit,
  CreationDate,
  ZZ1_DIGILOC_SDI as DIGILOC
}
