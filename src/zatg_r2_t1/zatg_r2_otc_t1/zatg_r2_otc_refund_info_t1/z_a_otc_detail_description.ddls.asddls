@EndUserText.label: 'View for magento detail description'
define  abstract entity Z_A_OTC_DETAIL_DESCRIPTION
 
{
    ItemId :   abap.char(12);
    ExpectedUnitQty : abap.char(10);
    ReasonCode :   abap.char(4);
    Description : abap.char(40);
    UnitQuantity :   abap.char(10);
    Sellable : abap.char(1);
//    ReasonCodeDescription             : composition [1..*] of Z_A_OTC_REASON_CODE;
//    ActionCodeDescription             : composition [1..*] of Z_A_OTC_ACTION_CODE;
    _MagentoOut      : association to parent Z_A_OTC_RETURN_MAGENTO_OUT;
    
}
