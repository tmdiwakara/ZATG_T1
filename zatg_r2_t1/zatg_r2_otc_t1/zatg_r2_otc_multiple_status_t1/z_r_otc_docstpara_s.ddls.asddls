@EndUserText.label: 'Parameters for Document Status Update Si'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_R_OTC_DOCSTPARA_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_OTC_DOCSTPARA'
  composition [0..*] of Z_I_OTC_DOCSTPARA as _ParametersForDocume
{
  key 1 as SingletonID,
  _ParametersForDocume,
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
