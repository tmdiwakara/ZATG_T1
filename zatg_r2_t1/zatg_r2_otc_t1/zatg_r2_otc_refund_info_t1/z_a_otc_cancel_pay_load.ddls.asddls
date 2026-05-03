@EndUserText.label: 'Abstract View for cancel event'
define abstract entity Z_A_OTC_CANCEL_PAY_LOAD
{
  @Event.qualifiesEventType      : true
  @Event.context.attribute       : 'xsapdoctype'
  DocType             : abap.char(10);
  @Event.qualifiesEventType      : true
  @Event.context.attribute       : 'xsaprejectcode'
  RejectionReasonCode : abap.char(4);
  App                 : abap.char(10);
  Operation           : abap.char(10);
  OrderNo             : abap.char(20);
  LineItems : abap.char(1333);

}
