@EndUserText.label: 'Maintain RTR Markup Percentages Singleto'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_RTR_MARKUP_PER_S
  provider contract transactional_query
  as projection on Z_I_RTR_MARKUP_PER_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _RtrMarkupPercentage : redirected to composition child Z_C_RTR_MARKUP_PER
  
}
