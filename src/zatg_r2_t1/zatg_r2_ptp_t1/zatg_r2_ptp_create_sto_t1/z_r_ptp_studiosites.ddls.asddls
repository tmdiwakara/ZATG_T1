@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType:{
  serviceQuality: #C,
  sizeCategory: #S,
  dataClass: #MASTER
}
@EndUserText.label: '##GENERATED ZPTP_PARAM_SITES'
define root view entity Z_R_PTP_STUDIOSITES
  as select from zptp_param_sites as StudioSites
{
  key purch_org as PurchOrg,
  key company_code as CompanyCode,
  key store_loc_id as StoreLocID,
  key studio_loc_id as StudioLocID,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  local_last_changed_at as LocalLastChangedAt
  
}
