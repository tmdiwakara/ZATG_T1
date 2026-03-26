@EndUserText.label: 'Maintain Order Payment Item Details'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define view entity Z_C_OTC_ORDPAYITM
  as projection on Z_I_OTC_ORDPAYITM
{
  key SalesOrder,
  key OrderType,
  key SalesOrg,
  key TranscnType,
  key PaymentSeq,
  key PaymentType,
  key CancellationId,
  TranscnFname,
  TranscnFval,
  Createdby,
  Createdat,
  Changedby,
  Changedat,
  @Consumption.hidden: true
  SingletonID,
  _OrderPaymentItemAll : redirected to parent Z_C_OTC_ORDPAYITM_S
  
}
