@EndUserText.label: 'Abstract View for shipment item detail'
define abstract entity Z_A_RTR_SHIP_ITEM_DETAIL
{
  LineId              : abap.int1(3);
  ItemId              : matnr;
  ItemDescription     : arktx;
  Quantity            : abap.int1(3);
  TotalPrice          : abap.char(11);
  OutboundHsCode      : abap.char(30);
  InboundHsCode       : abap.char(30);
  ManufacturerCountry : abap.char(3);
  NetWeight           : abap.char(1);
  GrossWeight         : abap.char(1);
  IsTaxPaid           : abap.char(3);
  _Main               : association to parent Z_A_RTR_SHIP_MAIN;
}
 