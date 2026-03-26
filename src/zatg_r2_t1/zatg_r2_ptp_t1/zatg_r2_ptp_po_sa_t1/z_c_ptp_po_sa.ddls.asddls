/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_PTP_PO_SA    --------------------------------------------*
*CDS Description : consumption view for Purchase Order Safe Arrival------*
*------------------------------------------------------------------------*
*Created/Changed by        | ----Date------| Change#/Transport-----------*
*Madhavi Kuruppu(TM6383)   |  20250827     | DS4K903899      ------------*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consumption view for PO sfa'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PTP_PO_SA
  provider contract transactional_query
  as projection on Z_R_PTP_PO_SA as PurchaseOrders
{
  key PurchaseOrder,
      PurchasingProcessingStatus,
      InterfaceType,
      Plant
}
