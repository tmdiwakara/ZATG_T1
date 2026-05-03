@EndUserText.label: 'View for SFCC product item'
define  abstract entity z_a_otc_product_item
 
{
    ShipmentId :   abap.char(15);
    ProductId : abap.char(12);
    RefundAmount :   abap.char(10);    
    Quantity :   abap.char(10);  

    _SFCCOut      : association to parent Z_A_OTC_RETURN_CANCEL_SFCC_OUT;
    
}
