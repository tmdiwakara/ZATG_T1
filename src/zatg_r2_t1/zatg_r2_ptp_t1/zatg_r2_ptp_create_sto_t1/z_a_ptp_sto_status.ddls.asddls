@EndUserText.label: 'PO Creation Status'
define abstract entity Z_A_PTP_STO_STATUS
{

  // PO Header Parameters
  @EndUserText.label: 'Document Type'
  PurchaseOrder     : ebeln;

  @EndUserText.label: 'Company Code'
  PurchaseOrderItem : ebelp;

  @EndUserText.label: 'Material'
  Material          : matnr;

  @EndUserText.label: 'Plant'
  Plant             : werks_d;

  ErrorMessage      : abap.char(255);
  
  IsError           : abap_boolean;

}
