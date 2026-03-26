@EndUserText.label: 'FAREYE Shipping status Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #M
@ObjectModel.usageType.dataClass: #MIXED
define root view entity Z_R_OTC_FAREYESHIPSTATUS_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_OTC_FAREYESHIPSTATUS'
  composition [0..*] of Z_I_OTC_FAREYESHIPSTATUS as _FareyeShippingStatu
{
  key 1 as SingletonID,
  _FareyeShippingStatu,
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  cast( '' as sxco_transport) as TransportRequestID,
  cast( 'X' as abap_boolean preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
