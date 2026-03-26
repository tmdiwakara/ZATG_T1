@EndUserText.label: 'PPM Project Cost Report Status'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_PPM_PROJCSTRPTSTAT
  as select from ZPPM_VRSTATUS
  association to parent Z_I_PPM_PROJCSTRPTSTAT_S as _PROJCSTRPTSTATALL on $projection.SingletonID = _PROJCSTRPTSTATALL.SingletonID
{
  key VR_STATUS as VrStatus,
  DESCR as Descr,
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
  _PROJCSTRPTSTATALL
  
}
