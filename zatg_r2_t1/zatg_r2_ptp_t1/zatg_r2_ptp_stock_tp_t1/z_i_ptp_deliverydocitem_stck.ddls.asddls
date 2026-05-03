@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery Doc Item Wrapper'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PTP_DELIVERYDOCITEM_STCK
  as select from I_DeliveryDocumentItem
{
  key DeliveryDocument,
  key DeliveryDocumentItem,
      Plant,
      Material,
      MaterialTypePrimary,
      DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      ActualDeliveryQuantity,
      GoodsMovementStatus,
      GoodsMovementType,
      InventorySpecialStockType,

      _DeliveryDocument
}
