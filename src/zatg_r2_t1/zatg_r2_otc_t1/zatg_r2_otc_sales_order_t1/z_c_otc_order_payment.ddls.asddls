@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consumption view for order payment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define root view entity Z_C_OTC_ORDER_PAYMENT
  provider contract transactional_query
  as projection on Z_R_OTC_ORDER_PAYMENT
{
  key SalesOrder,
  key EcomOrderNumber,
  key OrderType,
  key SalesOrg,
  key TranscnType,
  key PaymentSeq,
  key PaymentType,
  key CancellationID,
      CardType,
      @Semantics.amount.currencyCode: 'CurrencyCode'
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
      TaxDocUrl,
      CancellationTimestamp,
      Createdby,
      Createdat,
      Changedby,
      Changedat,
      /* Associations */

      // @OData.property.name: 'payitem'
      _PayItem : redirected to composition child Z_C_OTC_ORDER_PAY_ITEM
}
