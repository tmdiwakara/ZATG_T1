/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_MAT_DNLD_RSLT ---------------------------------------*
*CDS Description : Material Update - Download Template Result (Shared) --*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*Description : Shared abstract entity for all download action results ---*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Material Update - Download Template Result (Shared)'
define abstract entity Z_A_PTP_MAT_DNLD_RSLT
{
  file_name    : abap.string;
  file_content : abap.rawstring(0);
  mime_type    : abap.string;
  message_type : bapi_mtype;
  message      : bapi_msg;
}
