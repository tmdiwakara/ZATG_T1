@EndUserText.label: 'Maintain RTR WHT Codes by Country Single'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_RTR_WHT_CODES_S
  provider contract transactional_query
  as projection on Z_I_RTR_WHT_CODES_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _RtrWhtCodesByCountr : redirected to composition child Z_C_RTR_WHT_CODES
  
}
