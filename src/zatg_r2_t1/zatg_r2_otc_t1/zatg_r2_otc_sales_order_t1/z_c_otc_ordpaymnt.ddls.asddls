@EndUserText.label: 'Maintain Order Payment Details'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define view entity Z_C_OTC_ORDPAYMNT
  as projection on Z_I_OTC_ORDPAYMNT
{
  key SalesOrder,
  key OrderType,
  key SalesOrg,
  key TranscnType,
  key PaymentSeq,
  key PaymentType,
  key CancelationId,
      Amount,
      CurrencyCode,
      PayMethodid,
      TranscnId,
      AuthDate,
      AuthTime,
      PmntInstrmntId,
      FidocpostStatus,
      FiDocnumber,
      FiPostingmsg,
      InvOpTriggerd,
      Createdby,
      Createdat,
      Changedby,
      Changedat,
      @Consumption.hidden: true
      SingletonID,
      _OrderPaymentDetaAll : redirected to parent Z_C_OTC_ORDPAYMNT_S

}
