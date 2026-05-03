@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view for ZOTC_ORDPAYITM'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_OTC_ORDER_PAY_ITEM
  as select from zotc_ordpayitm
  association to parent Z_R_OTC_ORDER_PAYMENT as _PayHeader on  $projection.SalesOrder      = _PayHeader.SalesOrder
                                                            and $projection.EcomOrderNumber = _PayHeader.EcomOrderNumber
                                                            and $projection.OrderType       = _PayHeader.OrderType
                                                            and $projection.SalesOrg        = _PayHeader.SalesOrg
                                                            and $projection.TranscnType     = _PayHeader.TranscnType
                                                            and $projection.PaymentSeq      = _PayHeader.PaymentSeq
                                                            and $projection.PaymentType     = _PayHeader.PaymentType
                                                            and $projection.CancellationID  = _PayHeader.CancellationID
{
  key sales_order        as SalesOrder,
  key ecom_order_number  as EcomOrderNumber,
  key order_type         as OrderType,
  key sales_org          as SalesOrg,
  key transcn_type       as TranscnType,
  key payment_seq        as PaymentSeq,
  key payment_type       as PaymentType,
  key zz1_cancelation_id as CancellationID,
  key seq_no             as SeqNo,
      card_type          as CardType,
      transcn_fname      as TranscnFname,
      transcn_fval       as TranscnFval,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.lastChangedBy: true
      changedby          as Changedby,
      @Semantics.systemDateTime.lastChangedAt: true
      changedat          as Changedat,
      _PayHeader

}
