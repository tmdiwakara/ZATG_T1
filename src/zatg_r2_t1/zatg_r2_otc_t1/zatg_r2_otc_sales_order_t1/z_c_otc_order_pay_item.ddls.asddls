@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consumption view for order payment item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define view entity Z_C_OTC_ORDER_PAY_ITEM as projection on Z_I_OTC_ORDER_PAY_ITEM

{
    key SalesOrder,
    key EcomOrderNumber,
    key OrderType,
    key SalesOrg,
    key TranscnType,
    key PaymentSeq,
    key PaymentType,     
    key CancellationID,
    key SeqNo,
    CardType,
    TranscnFname,
    TranscnFval,
    Createdby,
    Createdat,
    Changedby,
    Changedat,
    /* Associations */
    _PayHeader : redirected to parent Z_C_OTC_ORDER_PAYMENT
  
}
