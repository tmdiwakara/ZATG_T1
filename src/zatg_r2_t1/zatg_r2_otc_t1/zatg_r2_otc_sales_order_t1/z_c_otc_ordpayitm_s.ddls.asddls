@EndUserText.label: 'Maintain Order Payment Item Details Sing'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define root view entity Z_C_OTC_ORDPAYITM_S
  provider contract transactional_query
  as projection on Z_R_OTC_ORDPAYITM_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _OrderPaymentItemDet : redirected to composition child Z_C_OTC_ORDPAYITM

}
