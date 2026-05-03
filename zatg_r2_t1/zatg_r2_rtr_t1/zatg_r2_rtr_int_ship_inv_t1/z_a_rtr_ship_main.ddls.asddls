@EndUserText.label: 'Abstract View for shipment'
define root abstract entity Z_A_RTR_SHIP_MAIN
{
  key OrderId              : abap.char(30);
      InvoiceFileName      : abap.char(20);
      InvoiceID            : abap.char(20);
      InvoiceDate          : abap.dats(8);
      InvoiceFormat        : abap.char(5);
      InvoiceImage         : abap.string(999999);
      Currency             : abap.char(5);
      Weight               : abap.char(1);
      DocumentCategory     : abap.char(4);
      DeliveryDocumentType : abap.char(4);
      isSend               : abap.char(1);

      ItemDetail           : composition [1..*] of Z_A_RTR_SHIP_ITEM_DETAIL;
}
