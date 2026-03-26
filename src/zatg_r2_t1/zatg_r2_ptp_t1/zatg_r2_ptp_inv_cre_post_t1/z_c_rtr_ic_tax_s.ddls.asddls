@EndUserText.label: 'Maintain RTR Inter Company Tax Codes Sin'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_RTR_IC_TAX_S
  provider contract transactional_query
  as projection on Z_I_RTR_IC_TAX_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _RtrInterCompanyTaxC : redirected to composition child Z_C_RTR_IC_TAX
  
}
