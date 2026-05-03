@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Declaration'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L
define root view entity Z_C_OTC_DECLARE_INF
  provider contract transactional_query
  as projection on Z_R_OTC_DECLARE_INF
{
  key Delivery,
  key PartnerCode,
  key EcomorgCode,
  key CipherMsg,
      EcomOrderNo,
      InvoiceNo,
      ResponseTy,
      DeclareNo,
      RequestNo,
      DecVersion,
      DecDatest,
      DecStatus,
      TranscType,
      JobScheduled
}
