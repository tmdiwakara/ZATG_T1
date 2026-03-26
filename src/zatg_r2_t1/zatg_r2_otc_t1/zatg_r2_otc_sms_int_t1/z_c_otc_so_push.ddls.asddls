/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_SO_PUSH               -------------------------------*
*CDS Description :  Sales Order Consumption View        -----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Madhavi Kuruppu (TM6383)           |  20251114     | DS4K903577       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for SO push'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_SO_PUSH
  provider contract transactional_query
  as projection on Z_R_OTC_SO_PUSH
{
  key SalesDocument,
      OMScode,
      DeliveryNo,
      SOCreate,
      ReturnOrderCancel
}
