@EndUserText.label: 'Maintain PPM Payment Certificate Type Si'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_PPM_PAY_CERT_TYPE_S
  provider contract transactional_query
  as projection on Z_I_PPM_PAY_CERT_TYPE_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _PpmPaymentCertifica : redirected to composition child Z_C_PPM_PAY_CERT_TYPE
  
}
