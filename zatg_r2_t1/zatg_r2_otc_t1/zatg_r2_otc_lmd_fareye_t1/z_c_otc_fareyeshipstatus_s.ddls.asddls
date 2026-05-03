@EndUserText.label: 'Maintain FAREYE Shipping status Singleto'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #M
@ObjectModel.usageType.dataClass: #MIXED
define root view entity Z_C_OTC_FAREYESHIPSTATUS_S
  provider contract transactional_query
  as projection on Z_R_OTC_FAREYESHIPSTATUS_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _FareyeShippingStatu : redirected to composition child Z_C_OTC_FAREYESHIPSTATUS
  
}
