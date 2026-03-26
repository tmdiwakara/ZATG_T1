/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_STO_PARAM                                            *
*CDS Description : STO Upload Action Parameters                          *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251021     | DS4K905788        --*
*Description : Input entity for STO ProcessExcel action                  *
*------------------------------------------------------------------------*/
@EndUserText.label: 'STO Upload Parameters'
define abstract entity Z_A_PTP_STO_PARAM
{
  @EndUserText.label: 'File ID'
  file_id     : sysuuid_x16;

  @EndUserText.label: 'Test Run Flag'
  is_test_run : abap_boolean;
}
