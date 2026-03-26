@EndUserText.label: 'Maintain ATG   Mapping Table V2 Singleto'
@AccessControl.authorizationCheck: #NOT_ALLOWED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_CA_MAPPING_S
  provider contract transactional_query
  as projection on Z_I_CA_MAPPING_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _Mapping : redirected to composition child Z_C_CA_MAPPING

}
