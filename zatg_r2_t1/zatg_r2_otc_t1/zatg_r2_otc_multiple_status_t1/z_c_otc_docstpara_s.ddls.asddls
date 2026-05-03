@EndUserText.label: 'Maintain Parameters for Document Status '
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_OTC_DOCSTPARA_S
  provider contract transactional_query
  as projection on Z_R_OTC_DOCSTPARA_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _ParametersForDocume : redirected to composition child Z_C_OTC_DOCSTPARA
  
}
