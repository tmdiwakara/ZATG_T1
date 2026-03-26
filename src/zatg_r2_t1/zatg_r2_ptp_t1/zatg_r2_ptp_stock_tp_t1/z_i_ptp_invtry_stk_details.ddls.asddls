@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Inventory Stock Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_INVTRY_STK_DETAILS
  as select distinct from Z_I_PTP_MARC_EXT as MaterialPlant

  association [1] to Z_I_PTP_STK_MATDOC as MaterialDoc on(
    MaterialDoc.Material  = MaterialPlant.Matnr
    and MaterialDoc.Plant = MaterialPlant.Werks
  )

{
  key MaterialPlant.Matnr as Material,
  key MaterialPlant.Werks as Plant,
  key MaterialDoc.Vendor,
      MaterialDoc.SpecialStockType,
      MaterialDoc.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.InTransitQty,
      MaterialDoc.ThresholdQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.PutAwayStk,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.StockOnHand,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.NonSellableQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.TsfReservedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.TsfExpectedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.RtvQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      MaterialDoc.CustomerResv,
      MaterialDoc.CrossListKuwait,
      MaterialDoc.CrossListSaudi,
      MaterialDoc.RefNo1,
      MaterialDoc.RefNo2,
      MaterialDoc.LocType,
      MaterialDoc.MaterialType
}
where
  MaterialDoc.SpecialStockType <> ' '
