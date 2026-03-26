@EndUserText.label: 'AR/AP Invoice Creation'
define root abstract entity Z_A_PTP_INVOICECREATE_OUT
{
  //dummy    : abap.char(1);
  IsValid   : abap_boolean; //H - Head Office R - Retail
  Reason : abap.char(255); //X - Valid, blank - Not Valid
}
