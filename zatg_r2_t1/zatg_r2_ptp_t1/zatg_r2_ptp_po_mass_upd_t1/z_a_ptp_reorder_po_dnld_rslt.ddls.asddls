/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PO_DNLD_RSLT                                         *
*CDS Description : PO Download Action Result                             *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251024     | DS4K905788        --*
*Description : Output entity for PO DownloadTemplate action              *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Re-Order PO Download Result'
define abstract entity Z_A_PTP_REORDER_PO_DNLD_RSLT
{
  @EndUserText.label: 'File Name'
  file_name    : abap.char(100);

  @EndUserText.label: 'File Content'
  file_content : abap.rawstring(0);

  @EndUserText.label: 'MIME Type'
  mime_type    : abap.char(100);

  @EndUserText.label: 'Message Type'
  message_type : abap.char(1);

  @EndUserText.label: 'Message'
  message      : abap.char(220);
}
