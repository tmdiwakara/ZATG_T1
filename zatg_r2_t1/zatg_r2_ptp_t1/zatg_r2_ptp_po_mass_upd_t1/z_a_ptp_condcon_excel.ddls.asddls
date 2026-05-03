@EndUserText.label: 'Contract Price Upload Excel'
define abstract entity Z_A_PTP_CONDCON_EXCEL
{
  @EndUserText.label: 'Vendor'
  vendor                : lifnr;
  
  @EndUserText.label: 'Valid From'
  valid_from            : abap.string;
  
  @EndUserText.label: 'Valid To'
  valid_to              : abap.string;
  
  @EndUserText.label: 'Material'
  material              : matnr;
  
  @EndUserText.label: 'Promotion'
  promotion             : waktion;
  
  @EndUserText.label: 'Site'
  dc_site               : werks_d;
  
  @EndUserText.label: 'Vendor Funding %'
  vendor_funding_pct    : abap.dec(5,2);
  
  @EndUserText.label: 'Condition Contract Type'
  condition_contract_type : abap.char(4);
 
}
