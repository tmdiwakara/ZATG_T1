@EndUserText.label: 'Parameter Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_R_CA_PARAMETERTABLE_S
  as select from    I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_CA_PARAMETERTABLE'
  composition [0..*] of Z_I_CA_PARAMETERTABLE as _ParameterTable
{
  key 1                                            as SingletonID,
      _ParameterTable,
      I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
      cast( '' as sxco_transport)                  as TransportRequestID,
      cast( 'X' as abap_boolean preserving type)   as HideTransport

}
where
  I_Language.Language = $session.system_language
