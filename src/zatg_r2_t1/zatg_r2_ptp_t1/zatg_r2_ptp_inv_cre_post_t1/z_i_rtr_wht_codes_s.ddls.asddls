@EndUserText.label: 'RTR WHT Codes by Country Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_RTR_WHT_CODES_S
  as select from I_Language
    left outer join ZRTR_ALLOC_WHT on 0 = 0
  composition [0..*] of Z_I_RTR_WHT_CODES as _RtrWhtCodesByCountr
{
  key 1 as SingletonID,
  _RtrWhtCodesByCountr,
  max( ZRTR_ALLOC_WHT.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
