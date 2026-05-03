/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_MI_FUACTVT                    -----------------------*
*CDS Description : Consumption view for Follow-Up Activity---------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Deepthi G (TM6701)   |  20250716     | DS4K903109                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Follow-Up Activity'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_MI_FUACTVT 
  provider contract transactional_query
  as projection on Z_R_OTC_MI_FUACTVT
{
    key FuCode,
    FuCodeDescription,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    Locallastchangedat
}
