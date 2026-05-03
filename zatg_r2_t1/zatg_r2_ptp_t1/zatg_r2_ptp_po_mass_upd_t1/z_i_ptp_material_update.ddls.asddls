/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_PTP_MATERIAL_UPDATE -------------------------------------*
*CDS Description : Material Update - Root (Global/SiteWise/Char/POS) ----*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*Description : Root view entity for Material Update actions -------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@AbapCatalog.viewEnhancementCategory: [#NONE]
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
@EndUserText.label: 'Material Update - Root (Global/SiteWise/Char/POS)'
define root view entity Z_I_PTP_MATERIAL_UPDATE
  as select from I_Language
{
  key 'X' as id
}
where Language = 'E'
