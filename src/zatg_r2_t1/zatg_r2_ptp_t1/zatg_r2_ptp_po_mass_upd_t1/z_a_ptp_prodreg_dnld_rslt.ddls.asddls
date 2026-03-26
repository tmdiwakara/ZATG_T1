/*-----------------------------------------------------------------------*
*                     Abstract Entity Definition                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PRODREG_DNLD_RSLT                                    *
*Description : Result entity for template download with file content     *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251016     | DS4K905788        --*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Download Template Result'
define abstract entity Z_A_PTP_PRODREG_DNLD_RSLT
{
  @EndUserText.label: 'File Name'
  FileName     : abap.char(255);
  
  @EndUserText.label: 'File Content'
  FileContent  : abap.rawstring(0);
  
  @EndUserText.label: 'MIME Type'
  MimeType     : abap.char(128);
  
  @EndUserText.label: 'File Size'
  FileSize     : abap.int4;
}
