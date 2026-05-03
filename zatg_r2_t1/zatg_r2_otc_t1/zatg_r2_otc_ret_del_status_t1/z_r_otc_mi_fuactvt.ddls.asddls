/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_MI_FUACTVT                    -----------------------*
*CDS Description : Root view for Follow-Up Activity---------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Follow-Up Activity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_MI_FUACTVT 
  as select from Z_I_OTC_MI_FUACTVT as MI_FU_Activity
{
    key FuCode          as FuCode,
    FuCodeDesc          as FuCodeDescription,
    @Semantics.user.createdBy: true
    CreatedBy           as CreatedBy,
    @Semantics.systemDateTime.createdAt: true
    CreatedAt           as CreatedAt,
    @Semantics.user.localInstanceLastChangedBy: true
    LastChangedBy       as LastChangedBy,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true   
    LastChangedAt       as LastChangedAt,
    @Semantics.systemDateTime.lastChangedAt: true        
    Locallastchangedat  as Locallastchangedat
}
