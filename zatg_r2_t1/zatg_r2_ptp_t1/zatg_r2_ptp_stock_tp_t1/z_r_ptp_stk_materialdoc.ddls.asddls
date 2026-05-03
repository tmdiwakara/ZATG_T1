@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View Material Doc Stock Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_PTP_STK_MATERIALDOC
  //as select from Z_I_PTP_STK_MATERIALDOC
  as select from Z_I_PTP_STK_MATDOC
{
  key MaterialDocument,
  key MaterialDocumentItem,
  key Vendor,
      Material,
      Plant,
      GoodsMovementType,
      SpecialStockType,
      CreateDateTime,
      RAPModifyfield,
      //Vendor,
      MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InTransitQty,
      ThresholdQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      PutAwayStk,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      StockOnHand,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      NonSellableQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      TsfReservedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      TsfExpectedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      RtvQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      CustomerResv,
      CrossListKuwait,
      CrossListSaudi,
      RefNo1,
      RefNo2,
      LocType,
      _Plants
}
