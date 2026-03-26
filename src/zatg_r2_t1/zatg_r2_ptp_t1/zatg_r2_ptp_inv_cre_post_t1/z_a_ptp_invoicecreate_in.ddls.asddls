@EndUserText.label: 'AR/AP Invoice Creation'
define root abstract entity Z_A_PTP_INVOICECREATE_IN
{
  //dummy    : abap.char(1);
  AllocType   : abap.char(1); //H - Head Office R - Retail
  InvoiceYear : abap.char(4);
  Quarter  : abap.char(2); //Q1,Q2,Q3,Q4
  Period   : abap.char(2); //01 to 12
  IsValid   : abap_boolean; //X - Valid, blank - Not Valid
}
