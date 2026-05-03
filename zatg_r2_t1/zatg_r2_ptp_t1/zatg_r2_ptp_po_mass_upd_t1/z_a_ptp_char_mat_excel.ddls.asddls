/*------------------------------------------------------------------------*
*                      CDS Abstract Entity                                *
*-------------------------------------------------------------------------*
*Object Name : Z_A_PTP_CHAR_MAT_EXCEL                                     *
*Description : Characteristics Material Update - Excel Upload (4 cols)    *
*-------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*-------------------------------------------------------------------------*
* 4 Columns: Size, Size Description, Color, Color Description             *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Characteristics Material Update - Excel'
define abstract entity Z_A_PTP_CHAR_MAT_EXCEL
{
  material_size     : abap.char(40);  // Size - Optional
  size_description  : abap.char(40);  // Size Description - Optional
  material_color    : abap.char(40);  // Color - Optional
  color_description : abap.char(40);  // Color Description - Optional
}
