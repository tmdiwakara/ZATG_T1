/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_SO_PUSH               -------------------------------*
*CDS Description : SO Document Root  View               -----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Madhavi Kuruppu (TM6383)           |  20251114     | DS4K903577       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for SO '
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_SO_PUSH as select from I_SalesDocument
{
    
     key SalesDocument,
     cast('' as zchar20 ) as OMScode,
     cast('' as zchar10 ) as DeliveryNo,
     cast('' as zchar1 ) as SOCreate,
     cast('' as zchar1 ) as ReturnOrderCancel
}
