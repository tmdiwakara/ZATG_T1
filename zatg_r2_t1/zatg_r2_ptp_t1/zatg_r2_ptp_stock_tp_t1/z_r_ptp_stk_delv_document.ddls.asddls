@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Stock Inventory'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_PTP_STK_DELV_DOCUMENT
  as select from Z_I_PTP_DELIVERYDOCUMENT
{
  key DeliveryDocument,
  key DeliveryDocumentItem,
      DeliveryDocumentType,
      Material,
      Plant,
      MaterialType,
      GoodsMovementType,
      SpecialStockType,
      RAPModifyfield,
      LocType
}
