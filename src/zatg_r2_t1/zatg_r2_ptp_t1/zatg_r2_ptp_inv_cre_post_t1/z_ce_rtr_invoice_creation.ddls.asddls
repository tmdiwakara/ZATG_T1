@EndUserText.label: 'Custom Entity for AR/AP Invoice Creation'
define root custom entity Z_CE_RTR_INVOICE_CREATION
{
  key Invoice_ID  : abap.char(10);
      Invice_type : abap.char(2);
      FiscalYear  : abap.char(4);
      Quarter     : abap.char(2);
      Period      : abap.char(3);
}
