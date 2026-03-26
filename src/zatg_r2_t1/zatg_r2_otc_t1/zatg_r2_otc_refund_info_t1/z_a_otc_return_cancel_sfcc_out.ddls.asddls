@EndUserText.label: 'Abstract View for SFCC return and cancel'
define root abstract entity Z_A_OTC_RETURN_CANCEL_SFCC_OUT
{
  key OrderNo        : abap.char(20);
      CancellationId : abap.char(35);
      RefundAmount   : abap.char(10);
      CurrencyCode   : abap.char(3);
      ProductItems   : composition [1..*] of z_a_otc_product_item;
      ShippingItems  : composition [1..*] of z_a_otc_shipping_item;
}
