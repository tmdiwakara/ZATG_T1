/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PURCHINFO_PARAM                                      *
*CDS Description : Purchase Info Record Upload Action Parameters         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Automation placeholder             |  20251019     | TBD               --*
*Description : Input entity for PIR ProcessExcel action                  *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Purchase Info Record Upload Parameters'
define abstract entity Z_A_PTP_PURCHINFO_PARAM
{
  @EndUserText.label: 'File ID'
  file_id     : sysuuid_x16;

  @EndUserText.label: 'Test Run Flag'
  is_test_run : abap_boolean;
}
