@EndUserText.label: 'Contract Upload Result'
define abstract entity Z_A_PTP_CONDCON_RESULT
{
  @EndUserText.label: 'Row Number'
  row_number      : abap.int4;
  
  @EndUserText.label: 'Vendor'
  vendor          : lifnr;
  
  @EndUserText.label: 'Material'
  material        : matnr;
  
  @EndUserText.label: 'Promotion'
  promotion       : waktion;
  
  @EndUserText.label: 'DC/Site'
  dc_site         : werks_d;
  
  @EndUserText.label: 'Contract Number'
  contract_number : vbeln;
  
  @EndUserText.label: 'Status'
  status          : abap.char(1);
  
  @EndUserText.label: 'Message Type'
  message_type    : symsgty;
  
  @EndUserText.label: 'Message'
  message         : abap.string(0);
  
  @EndUserText.label: 'Field Name'
  field_name      : abap.string(0);
}
