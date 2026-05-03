@EndUserText.label: 'Download Template Result'
define abstract entity Z_A_MDM_PRODREG_DNLD_RSLT
{
  @EndUserText.label: 'File Name'
  FileName    : abap.char(255);

  @EndUserText.label: 'File Content'
  FileContent : abap.rawstring(0);

  @EndUserText.label: 'MIME Type'
  MimeType    : abap.char(128);

  @EndUserText.label: 'File Size'
  FileSize    : abap.int4;
}
