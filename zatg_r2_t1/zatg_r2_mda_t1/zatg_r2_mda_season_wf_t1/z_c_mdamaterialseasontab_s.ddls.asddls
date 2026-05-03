@EndUserText.label: 'Maintain Material Season Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_MdaMaterialSeasonTab_S
  provider contract transactional_query
  as projection on Z_I_MdaMaterialSeasonTab_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _MaterialSeasonTab : redirected to composition child Z_C_Mda_MaterialSeasonTab
  
}
