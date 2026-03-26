@EndUserText.label: 'Contract Template Download Result'
define abstract entity Z_A_PTP_CONDCON_DNLD_RSLT
{
  @EndUserText.label: 'File Name'
  filename    : abap.string(0);
  
  @EndUserText.label: 'File Content'
  filecontent : abap.rawstring(0);
  
  @EndUserText.label: 'MIME Type'
  mimetype    : abap.string(0);
  
  @EndUserText.label: 'File Size'
  filesize    : abap.int4;
}
