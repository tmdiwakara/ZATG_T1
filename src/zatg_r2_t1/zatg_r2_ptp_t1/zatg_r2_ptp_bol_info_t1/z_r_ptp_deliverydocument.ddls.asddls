/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_PTP_DeliveryDocument-------------------------*
*CDS Description : Root view entity for ODATA service -------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Asiri M (TM6535)  |  20250801  | DS4K903121        ---------*
*Description : This view is base for Odata service creation--*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rootview entity for I_DeliveryDocument'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_PTP_DeliveryDocument
  as select from I_DeliveryDocument
{
  key DeliveryDocument,
      DeliveryDocumentType,
      DeliveryIsInPlant,
      ReceivingPlant,
      ShippingPoint,
      HandlingUnitInStock,
      Warehouse,
      '' as RAPModifyfield,
      OrderID,
      _ReceivingPlant,
      _ShippingPoint,
      _Warehouse

}
