@EndUserText.label: 'PTP Email Distribution List'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_PTP_EMAILDIST
  as select from ZPTP_EMAIL_RECIP
  association to parent Z_I_PTP_EMAILDIST_S as _PtpEmailDistribuAll on $projection.SingletonID = _PtpEmailDistribuAll.SingletonID
{
  key STUDIO_LOC_ID as StudioLocId,
  EMAIL_ADDRESS as EmailAddress,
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
  _PtpEmailDistribuAll
  
}
