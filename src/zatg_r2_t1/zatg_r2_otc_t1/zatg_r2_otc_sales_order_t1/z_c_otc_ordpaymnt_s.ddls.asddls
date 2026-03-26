@EndUserText.label: 'Maintain Order Payment Details Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define root view entity Z_C_OTC_ORDPAYMNT_S
  provider contract transactional_query
  as projection on Z_R_OTC_ORDPAYMNT_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _OrderPaymentDetails : redirected to composition child Z_C_OTC_ORDPAYMNT
  
}
