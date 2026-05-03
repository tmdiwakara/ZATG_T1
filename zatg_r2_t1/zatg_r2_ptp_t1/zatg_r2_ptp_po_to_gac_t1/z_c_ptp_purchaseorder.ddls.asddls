/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PTP_PURCHASEORDER ---------------------------*
*CDS Description : Consumption for Z_R_PURCHASEORDER --------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Asiri M (TM6535)  |  20250704  | DS4K902372      -----------*
*Description : T1 projection to create Odata service---------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Z_R_PURCHASEORDER'
@ObjectModel.usageType: {serviceQuality: #C, sizeCategory: #L, dataClass: #TRANSACTIONAL}
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_PTP_PURCHASEORDER
  provider contract transactional_query
  as projection on Z_R_PurchaseOrder as PurchaseOrders
{
  key PurchaseOrder,      
      PurchasingProcessingStatus, 
      InterfaceType,    
      Plant
}
