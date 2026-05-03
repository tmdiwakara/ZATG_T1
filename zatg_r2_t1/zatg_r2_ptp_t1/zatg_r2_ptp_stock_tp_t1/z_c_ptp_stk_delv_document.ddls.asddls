@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View Delivery Stock'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_PTP_STK_DELV_DOCUMENT
  provider contract transactional_query
  as projection on Z_R_PTP_STK_DELV_DOCUMENT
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
