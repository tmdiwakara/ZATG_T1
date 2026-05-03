@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view Inventory Stock Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity Z_C_PTP_INVTRY_STK_DETAILS
  provider contract transactional_query
  as projection on Z_R_PTP_INVTRY_STK_DETAILS as InvStock
{
  key InvStock.Material,
  key InvStock.Plant,
  key InvStock.Vendor,
      InvStock.SpecialStockType,
      InvStock.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.InTransitQty,
      InvStock.ThresholdQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.PutAwayStk,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.StockOnHand,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.NonSellableQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.TsfReservedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.TsfExpectedQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.RtvQty,
      @Semantics.quantity.unitOfMeasure : 'MaterialBaseUnit'
      InvStock.CustomerResv,
      InvStock.CrossListKuwait,
      InvStock.CrossListSaudi,
      InvStock.RefNo1,
      InvStock.RefNo2,
      InvStock.LocType,
      InvStock.MaterialType
}
