@EndUserText.label: 'RTR Inter Company Tax Codes Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_RTR_IC_TAX_S
  as select from I_Language
    left outer join ZRTR_IC_TAX on 0 = 0
  composition [0..*] of Z_I_RTR_IC_TAX as _RtrInterCompanyTaxC
{
  key 1 as SingletonID,
  _RtrInterCompanyTaxC,
  max( ZRTR_IC_TAX.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
