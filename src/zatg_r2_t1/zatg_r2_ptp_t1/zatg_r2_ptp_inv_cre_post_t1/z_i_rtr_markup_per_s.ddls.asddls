@EndUserText.label: 'RTR Markup Percentages Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_RTR_MARKUP_PER_S
  as select from I_Language
    left outer join ZRTR_MU_PER on 0 = 0
  composition [0..*] of Z_I_RTR_MARKUP_PER as _RtrMarkupPercentage
{
  key 1 as SingletonID,
  _RtrMarkupPercentage,
  max( ZRTR_MU_PER.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
