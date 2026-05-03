@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for IBD document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X 
@ObjectModel.usageType.sizeCategory: #M 
@ObjectModel.usageType.dataClass:#MIXED
define root view entity Z_R_PTP_IBDDocument
  as select from I_DeliveryDocument
{
  key DeliveryDocument,
      DeliveryDocumentType,
      DeliveryIsInPlant,
      ReceivingPlant,
      OverallSDProcessStatus,
      ShippingPoint,
      HandlingUnitInStock,
      Warehouse,
      '' as RAPModifyfield,
//      cast('' as abap.dats) as ReceDate,
      OrderID,
      _ReceivingPlant,
      _ShippingPoint,
      _Warehouse

}
