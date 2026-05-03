/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PTP_DELIVERYDOCUMENT-------------------------*
*CDS Description : Consumption view entity for ODATA service *
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Asiri M (TM6535)  |  20250801  | DS4K903121        ---------*
*Description : This view is base for Odata service creation--*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection on Z_R_PTP_DELIVERYDOCUMENT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_PTP_DELIVERYDOCUMENT
  provider contract transactional_query
  as projection on Z_R_PTP_DeliveryDocument as DeliveryDocument
{
  key DeliveryDocument,
      DeliveryDocumentType,
      ReceivingPlant,
      RAPModifyfield
}
