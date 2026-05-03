@EndUserText.label: 'Copy Order Payment Item Details'
define abstract entity Z_A_OTC_ORDPAYITM
{
  @EndUserText.label: 'New Sales Document'
  SalesOrder : VBELN_VA;
  @EndUserText.label: 'New Sales Doc. Type'
  OrderType : AUART;
  @EndUserText.label: 'New Sales Org.'
  SalesOrg : VKORG;
  @EndUserText.label: 'New Transaction Type'
  TranscnType : ZTRANSCNTYPE;
  @EndUserText.label: 'New Payment Sequence'
  PaymentSeq : ZPAYMNTSEQ;
  @EndUserText.label: 'New Payment Type'
  PaymentType : ZPAYMNTTYPE;
  
}
