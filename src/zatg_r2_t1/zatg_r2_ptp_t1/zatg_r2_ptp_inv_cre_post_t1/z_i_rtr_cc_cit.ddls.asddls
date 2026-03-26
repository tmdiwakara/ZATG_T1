@EndUserText.label: 'RTR Company Code CIT Groups'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_RTR_CC_CIT
  as select from ZRTR_CC_CIT_GRP
  association to parent Z_I_RTR_CC_CIT_S as _RtrCompanyCodeCiAll on $projection.SingletonID = _RtrCompanyCodeCiAll.SingletonID
{
  key BUKRS as Bukrs,
  CIT_GROUP as CitGroup,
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
  _RtrCompanyCodeCiAll
  
}
