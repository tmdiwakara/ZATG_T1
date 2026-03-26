@EndUserText.label: 'PTP Email Distribution List Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_PTP_EMAILDIST_S
  as select from I_Language
    left outer join ZPTP_EMAIL_RECIP on 0 = 0
  composition [0..*] of Z_I_PTP_EMAILDIST as _PtpEmailDistributio
{
  key 1 as SingletonID,
  _PtpEmailDistributio,
  max( ZPTP_EMAIL_RECIP.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
