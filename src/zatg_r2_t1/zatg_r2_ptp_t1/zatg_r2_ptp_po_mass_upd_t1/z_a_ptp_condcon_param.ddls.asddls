define abstract entity Z_A_PTP_CONDCON_PARAM
{
  @EndUserText.label: 'File ID'
  file_id     : sysuuid_x16;

  @EndUserText.label: 'Test Run Flag'
  is_test_run : abap_boolean;
}
