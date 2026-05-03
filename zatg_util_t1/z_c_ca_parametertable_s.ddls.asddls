@EndUserText.label: 'Maintain Parameter Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_CA_PARAMETERTABLE_S
  provider contract transactional_query
  as projection on Z_R_CA_PARAMETERTABLE_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _ParameterTable : redirected to composition child Z_C_CA_PARAMETERTABLE

}
