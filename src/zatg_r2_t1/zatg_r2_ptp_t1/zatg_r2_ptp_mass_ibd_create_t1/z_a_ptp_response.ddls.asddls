@EndUserText.label: 'Abstract entity to return the response'
define abstract entity Z_A_PTP_RESPONSE

{
  status        : abap.char(1);
  PurchaseOrder : ebeln;
  orditm        : ebelp;
  material      : matnr;
  message       : abap.string(256);
  filename      : abap.string(256);
  createdby     : abap.char(12);
  createdon     : timestamp;
}
