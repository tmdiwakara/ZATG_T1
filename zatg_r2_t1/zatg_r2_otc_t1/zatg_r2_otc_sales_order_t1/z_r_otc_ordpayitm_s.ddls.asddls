@EndUserText.label: 'Order Payment Item Details Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define root view entity Z_R_OTC_ORDPAYITM_S
  as select from I_Language
    left outer join zotc_ordpayitm on 0 = 0
  composition [0..*] of Z_I_OTC_ORDPAYITM as _OrderPaymentItemDet
{
  key 1 as SingletonID,
  _OrderPaymentItemDet,
  max( zotc_ordpayitm.changedat ) as LastChangedAtMax,
  cast( '' as sxco_transport) as TransportRequestID,
  cast( 'X' as abap_boolean preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
