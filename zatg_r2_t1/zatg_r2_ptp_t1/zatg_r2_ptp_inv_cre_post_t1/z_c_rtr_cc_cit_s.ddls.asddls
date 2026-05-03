@EndUserText.label: 'Maintain RTR Company Code CIT Groups Sin'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_RTR_CC_CIT_S
  provider contract transactional_query
  as projection on Z_I_RTR_CC_CIT_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _RtrCompanyCodeCitGr : redirected to composition child Z_C_RTR_CC_CIT
  
}
