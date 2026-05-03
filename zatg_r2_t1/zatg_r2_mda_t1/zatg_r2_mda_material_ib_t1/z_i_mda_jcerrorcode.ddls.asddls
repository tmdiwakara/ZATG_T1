@EndUserText.label: 'Jimmy Choo Error Code Table'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_MDA_JCERRORCODE
  as select from ZTMDA_JIMMY_ECOD
  association to parent Z_R_MDA_JCERRORCODE_S as _JimmyChooErrorCoAll on $projection.SingletonID = _JimmyChooErrorCoAll.SingletonID
{
  key ZEEEOR_CODE as ZeeeorCode,
  ZERROR_DESC as ZerrorDesc,
  ZFIELD_ID as ZfieldId,
  ZTEAM as Zteam,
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
  _JimmyChooErrorCoAll
  
}
