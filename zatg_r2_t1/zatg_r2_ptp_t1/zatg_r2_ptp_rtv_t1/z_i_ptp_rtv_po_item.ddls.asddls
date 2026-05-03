@EndUserText.label: 'PTP RTV PO Processing (Item)'
define abstract entity Z_I_PTP_RTV_PO_ITEM {
  key UUID     : abap.char(32);
  key PosNo    : abap.numc(5);

  Material     : abap.char(40);
  Plant        : abap.char(4);

  @Semantics.unitOfMeasure: true
  OrderUnit    : abap.unit(3);

  @Semantics.currencyCode: true
  ItemCurrency : abap.cuky;

  @Semantics.quantity.unitOfMeasure: 'OrderUnit'
  OrderQuantity     : abap.quan(13,3);

  @Semantics.amount.currencyCode: 'ItemCurrency'
  NetPriceAmount    : abap.curr(13,2);

  @Semantics.quantity.unitOfMeasure: 'OrderUnit'
  NetPriceQuantity  : abap.quan(13,3);

  ItemNote          : abap.char(125);

  // REQUIRED by the composition on the header:
  _to_parent : association to parent Z_I_PTP_RTV_PO_REQ
                 on _to_parent.UUID = $projection.UUID;
}
