@EndUserText.label: 'Order Payment Details'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #L
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
define view entity Z_I_OTC_ORDPAYMNT
  as select from zotc_ordpaymnt
  association to parent Z_R_OTC_ORDPAYMNT_S as _OrderPaymentDetaAll on $projection.SingletonID = _OrderPaymentDetaAll.SingletonID
{
  key sales_order        as SalesOrder,
  key order_type         as OrderType,
  key sales_org          as SalesOrg,
  key transcn_type       as TranscnType,
  key payment_seq        as PaymentSeq,
  key payment_type       as PaymentType,
  key zz1_cancelation_id as CancelationId,
      amount             as Amount,
      currency_code      as CurrencyCode,
      pay_methodid       as PayMethodid,
      transcn_id         as TranscnId,
      auth_date          as AuthDate,
      auth_time          as AuthTime,
      pmnt_instrmnt_id   as PmntInstrmntId,
      fidocpost_status   as FidocpostStatus,
      fi_docnumber       as FiDocnumber,
      fi_postingmsg      as FiPostingmsg,
      inv_op_triggerd    as InvOpTriggerd,
      taxdoc_url         as TaxdocUrl,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.lastChangedBy: true
      changedby          as Changedby,
      @Semantics.systemDateTime.lastChangedAt: true
      changedat          as Changedat,
      1                  as SingletonID,
      _OrderPaymentDetaAll

}
