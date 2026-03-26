@EndUserText.label: 'Maintain PTP Email Distribution List'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_PTP_EMAILDIST
  as projection on Z_I_PTP_EMAILDIST
{
  key StudioLocId,
  EmailAddress,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _PtpEmailDistribuAll : redirected to parent Z_C_PTP_EMAILDIST_S
  
}
