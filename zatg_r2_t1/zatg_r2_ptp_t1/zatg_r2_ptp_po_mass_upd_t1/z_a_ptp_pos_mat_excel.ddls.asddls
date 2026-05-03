/*------------------------------------------------------------------------*
*                      CDS Abstract Entity                                *
*-------------------------------------------------------------------------*
*Object Name : Z_A_PTP_POS_MAT_EXCEL                                      *
*Description : POS Material Update - Excel Upload Structure (6 cols)      *
*-------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*-------------------------------------------------------------------------*
* 6 Columns: MATNR, VKORG, VTWEG, WERKS, DATAE, RBZUL                     *
*------------------------------------------------------------------------*/
@EndUserText.label: 'POS Material Update - Excel Structure'
define abstract entity Z_A_PTP_POS_MAT_EXCEL
{
  matnr : matnr;           // Material Number - Mandatory
  vkorg : vkorg;           // Sales Organization - Mandatory
  vtweg : vtweg;           // Distribution Channel - Mandatory
  werks : werks_d;         // Plant - Mandatory
  datae : abap.dats;       // Date (DATAE) - Optional
  rbzul : abap.char(1);    // Rebate Allowed (RBZUL) - Optional
}
