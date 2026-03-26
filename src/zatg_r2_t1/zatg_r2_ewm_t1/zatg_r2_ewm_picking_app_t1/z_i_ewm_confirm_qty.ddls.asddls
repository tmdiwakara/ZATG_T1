@EndUserText.label: 'Confirm the Quantity'
define abstract entity Z_I_EWM_CONFIRM_QTY
{
  Product       : matnr;
  TaskNumber    : abap.numc(12);
  TargetQty     : abap.int4;
  ActualQty     : abap.int4;
  DifferenceQty : abap.int4;
  ExceptionCode : abap.char(4);
  BusCon        : abap.char(3);
  ExecStep      : abap.char(2);
}
