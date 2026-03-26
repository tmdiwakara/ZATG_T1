/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PO_PARAM                                             *
*CDS Description : PO Upload Action Parameters                           *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251024     | DS4K905788        --*
*Description : Input entity for PO ProcessExcel action                   *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Re-Order PO Upload Parameters'
define abstract entity Z_A_PTP_REORDER_PO_PARAM
{
  @EndUserText.label: 'File ID'
  file_id     : sysuuid_x16;

  @EndUserText.label: 'Test Run Flag'
  is_test_run : abap_boolean;
}
