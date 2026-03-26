/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_MDA_PRODCOST     -----------------------------------*
*CDS Description :Manage Cost Master   ----*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250528     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manage Cost Master'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_MDA_PRODCOST
  provider contract transactional_query
  as projection on Z_R_MDA_PRODCOST
{
  key Country,
  key CostDetail,
  key Category,
  key NotifyingBody,
  key CostDriver,
      CostInAed,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
