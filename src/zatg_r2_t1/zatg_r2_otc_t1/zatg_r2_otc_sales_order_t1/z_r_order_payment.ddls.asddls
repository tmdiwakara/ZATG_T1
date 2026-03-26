@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'root view for order payment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define root view entity Z_R_ORDER_PAYMENT as select from zotc_ordpaymnt
{  
  key sales_order as SalesOrder,
  key order_type as OrderType,
  key sales_org as SalesOrg,
  key transcn_type as TranscnType,
  key payment_seq as PaymentSeq,
  key payment_type as PaymentType,
  @Semantics.amount.currencyCode: 'CurrencyCode'
  amount as Amount,
  currency_code as CurrencyCode,
  pay_methodid as PayMethodid,
  transcn_id as TranscnId,
  auth_date as AuthDate,
  auth_time as AuthTime,
  pmnt_instrmnt_id as PmntInstrmntId,
  fidocpost_status as FidocpostStatus,
  fi_docnumber as FiDocnumber,
  fi_postingmsg as FiPostingmsg,
  inv_op_triggerd as InvOpTriggerd,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  changedby as Changedby,
  @Semantics.systemDateTime.lastChangedAt: true
  changedat as Changedat
}
