@EndUserText.label: 'View for magento detail description'
define  abstract entity Z_A_OTC_LINE_ITEM
 
{
    ItemId :   abap.char(12);  
    _SFCC      : association to parent  Z_A_OTC_RETURN_CANCEL_SFCC;
    
}
