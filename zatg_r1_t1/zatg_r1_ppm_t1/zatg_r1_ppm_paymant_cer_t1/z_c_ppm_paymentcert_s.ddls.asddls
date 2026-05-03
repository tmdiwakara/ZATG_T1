@EndUserText.label: 'Maintain PPM Payment Certificate Status '
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_PPM_PaymentCert_S
  provider contract transactional_query
  as projection on Z_I_PPM_PaymentCert_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _PpmPaymentCert : redirected to composition child Z_C_PPM_PaymentCert
  
}
