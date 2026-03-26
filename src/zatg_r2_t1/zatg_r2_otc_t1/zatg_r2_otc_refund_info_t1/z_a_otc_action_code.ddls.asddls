@EndUserText.label: 'Abstract View for reason code'
define abstract entity Z_A_OTC_ACTION_CODE
  
{
   UnitQuantity :   abap.char(10);
   Sellable : abap.char(1);
    _DetailDescription      : association to parent Z_A_OTC_DETAIL_DESCRIPTION;
    
}
