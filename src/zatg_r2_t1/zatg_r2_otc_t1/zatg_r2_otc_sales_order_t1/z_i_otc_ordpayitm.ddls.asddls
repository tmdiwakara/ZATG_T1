@EndUserText.label: 'Order Payment Item Details'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define view entity Z_I_OTC_ORDPAYITM
  as select from zotc_ordpayitm
  association to parent Z_R_OTC_ORDPAYITM_S as _OrderPaymentItemAll on $projection.SingletonID = _OrderPaymentItemAll.SingletonID
{
  key sales_order as SalesOrder,
  key order_type as OrderType,
  key sales_org as SalesOrg,
  key transcn_type as TranscnType,
  key payment_seq as PaymentSeq,
  key payment_type as PaymentType,
  key zz1_cancelation_id as CancellationId,
  transcn_fname as TranscnFname,
  transcn_fval as TranscnFval,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  changedby as Changedby,
  @Semantics.systemDateTime.lastChangedAt: true
  changedat as Changedat,
  1 as SingletonID,
  _OrderPaymentItemAll
  
}
