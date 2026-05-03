@EndUserText.label: 'Abstract View for Magento return'
define root abstract entity Z_A_OTC_RETURN_MAGENTO_OUT
{
  key RMANo             : abap.char(35);
      CustomerOrderNo   : abap.char(35);
      DetailDescription : composition [1..*] of Z_A_OTC_DETAIL_DESCRIPTION;
}
