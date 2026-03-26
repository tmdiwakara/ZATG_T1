@EndUserText.label: 'Abstract View for return event'
define abstract entity Z_A_OTC_RETURN_PAY_LOAD
{
  @Event.qualifiesEventType      : true
  @Event.context.attribute       : 'xsapdoctype'
  DocType          : abap.char(10);
  @Event.qualifiesEventType      : true
  @Event.context.attribute       : 'xsapdoccategory'
  DocumentCategory : abap.char(4);
  App              : abap.char(10);
  Operation        : abap.char(10);
  CMRNo            : abap.char(13);

}
