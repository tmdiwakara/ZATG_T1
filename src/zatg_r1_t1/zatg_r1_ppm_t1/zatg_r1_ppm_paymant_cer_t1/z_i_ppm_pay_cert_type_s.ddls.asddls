@EndUserText.label: 'PPM Payment Certificate Type Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_PPM_PAY_CERT_TYPE_S
  as select from I_Language
    left outer join ZPPM_PCTYPE on 0 = 0
  composition [0..*] of Z_I_PPM_PAY_CERT_TYPE as _PpmPaymentCertifica
{
  key 1 as SingletonID,
  _PpmPaymentCertifica,
  max( ZPPM_PCTYPE.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
