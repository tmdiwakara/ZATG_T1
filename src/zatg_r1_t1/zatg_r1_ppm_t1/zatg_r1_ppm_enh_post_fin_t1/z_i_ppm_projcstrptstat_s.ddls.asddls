@EndUserText.label: 'PPM Project Cost Report Status Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_PPM_PROJCSTRPTSTAT_S
  as select from I_Language
    left outer join ZPPM_VRSTATUS on 0 = 0
  composition [0..*] of Z_I_PPM_PROJCSTRPTSTAT as _PROJCSTRPTSTAT
{
  key 1 as SingletonID,
  _PROJCSTRPTSTAT,
  max( ZPPM_VRSTATUS.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
