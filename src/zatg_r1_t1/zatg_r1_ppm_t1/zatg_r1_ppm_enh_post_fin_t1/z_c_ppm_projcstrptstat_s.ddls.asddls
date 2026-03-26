@EndUserText.label: 'Maintain PPM Project Cost Report Status '
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_PPM_PROJCSTRPTSTAT_S
  provider contract transactional_query
  as projection on Z_I_PPM_PROJCSTRPTSTAT_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _PROJCSTRPTSTAT : redirected to composition child Z_C_PPM_PROJCSTRPTSTAT
  
}
