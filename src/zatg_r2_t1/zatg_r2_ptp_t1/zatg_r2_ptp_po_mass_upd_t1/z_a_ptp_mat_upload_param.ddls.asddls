/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_MAT_UPLOAD_PARAM ------------------------------------*
*CDS Description : Material Update - Upload Parameter (Shared) ----------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*Description : Shared abstract entity for all upload action parameters --*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Material Update - Upload Parameter (Shared)'
define abstract entity Z_A_PTP_MAT_UPLOAD_PARAM
{
  file_id      : sysuuid_x16;
  file_name    : abap.string;
  is_test_run  : abap_boolean;
}
