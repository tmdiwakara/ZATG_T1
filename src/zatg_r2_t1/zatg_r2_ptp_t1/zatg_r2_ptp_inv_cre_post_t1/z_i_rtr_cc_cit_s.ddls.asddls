@EndUserText.label: 'RTR Company Code CIT Groups Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_RTR_CC_CIT_S
  as select from I_Language
    left outer join ZRTR_CC_CIT_GRP on 0 = 0
  composition [0..*] of Z_I_RTR_CC_CIT as _RtrCompanyCodeCitGr
{
  key 1 as SingletonID,
  _RtrCompanyCodeCitGr,
  max( ZRTR_CC_CIT_GRP.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
