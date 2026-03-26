@EndUserText.label: 'PTP Studio Sites'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_PTP_StudioSite
  as select from ZPTP_PARAM_SITES
  association to parent Z_I_PTP_StudioSite_S as _PtpStudioSitesAll on $projection.SingletonID = _PtpStudioSitesAll.SingletonID
{
  key COMPANY_CODE as CompanyCode,
  key PURCH_ORG as PurchOrg,
  key STORE_LOC_ID as StoreLocId,
  key STUDIO_LOC_ID as StudioLocId,
  @Semantics.user.createdBy: true
  CREATED_BY as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  CREATED_AT as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  LAST_CHANGED_BY as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  LAST_CHANGED_AT as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  LOCAL_LAST_CHANGED_AT as LocalLastChangedAt,
  1 as SingletonID,
  _PtpStudioSitesAll
  
}
