@EndUserText.label: 'PPM Payment Certificate Type'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_PPM_PAY_CERT_TYPE
  as select from ZPPM_PCTYPE
  association to parent Z_I_PPM_PAY_CERT_TYPE_S as _PpmPaymentCertifAll on $projection.SingletonID = _PpmPaymentCertifAll.SingletonID
{
  key PC_TYPE as PcType,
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
  _PpmPaymentCertifAll
  
}
