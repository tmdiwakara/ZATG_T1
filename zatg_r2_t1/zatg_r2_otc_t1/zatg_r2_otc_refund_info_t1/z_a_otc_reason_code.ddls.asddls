@EndUserText.label: 'Abstract View for reason code'
define abstract entity Z_A_OTC_REASON_CODE
  
{
   ReasonCode :   abap.char(4);
   Description : abap.char(40);
   _DetailDescription      : association to parent Z_A_OTC_DETAIL_DESCRIPTION;
    
}
