@EndUserText.label: 'Abstract View for SFCC return and cancel'
define root abstract entity Z_A_OTC_RETURN_CANCEL_SFCC 
{
     CMRNo  : abap.char(13);
     orderNo : abap.char(20);
     Operation : abap.char(10);
     LineItems             : composition [1..*] of Z_A_OTC_LINE_ITEM;
     
   
}
