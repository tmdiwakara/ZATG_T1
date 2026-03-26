/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PURCHINFO_DNLD_RSLT ---------------------------------*
*CDS Description : PIR template download result entity ------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251019     | DS4K905788        --*
*Description : Result of PIR template download action -------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'PIR Download Template Result'
define abstract entity Z_A_PTP_PURCHINFO_DNLD_RSLT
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
