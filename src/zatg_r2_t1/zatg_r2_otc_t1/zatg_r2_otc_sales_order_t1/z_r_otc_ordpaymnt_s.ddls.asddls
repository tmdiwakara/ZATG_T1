@EndUserText.label: 'Order Payment Details Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define root view entity Z_R_OTC_ORDPAYMNT_S
  as select from I_Language
    left outer join zotc_ordpaymnt on 0 = 0
  composition [0..*] of Z_I_OTC_ORDPAYMNT as _OrderPaymentDetails
{
  key 1 as SingletonID,
  _OrderPaymentDetails,
  max( zotc_ordpaymnt.changedat ) as LastChangedAtMax,
  cast( '' as sxco_transport) as TransportRequestID,
  cast( 'X' as abap_boolean preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
