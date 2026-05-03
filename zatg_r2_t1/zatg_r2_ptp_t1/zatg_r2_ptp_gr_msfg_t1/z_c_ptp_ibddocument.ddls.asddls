@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view entity for ODATA serv'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #X 
@ObjectModel.usageType.sizeCategory: #M 
@ObjectModel.usageType.dataClass:#MIXED 
define root view entity Z_C_PTP_IBDDocument 
  provider contract transactional_query
  as projection on Z_R_PTP_IBDDocument as DeliveryDocument
{
  key DeliveryDocument,
      DeliveryDocumentType,
      ReceivingPlant,
      OverallSDProcessStatus,
      RAPModifyfield
//      ReceDate
}
