/*------------------------------------------------------------------------*
*                      CDS Abstract Entity                                *
*-------------------------------------------------------------------------*
*Object Name : Z_A_PTP_GLOBAL_MAT_EXCEL                                   *
*Description : Global Material Update - Excel Upload Structure (9 cols)   *
*-------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*-------------------------------------------------------------------------*
* 9 Columns for Global Material Update template                           *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Global Material Update - Excel Structure'
define abstract entity Z_A_PTP_GLOBAL_MAT_EXCEL
{
  variant_material      : matnr;           // Variant Material - Mandatory
  country_of_origin     : land1_stml;      // C/R of Origin (MAW1-WHERL) - Optional
  material_description  : maktx;           // Material Description - Optional
  long_text_en          : abap.string;     // Long text- EN - Optional
  long_text_ar          : abap.string;     // Long text- AR - Optional
  brand                 : abap.char(40);   // Brand - Optional
  material_status       : abap.char(2);    // Material Status - MARA Based - Optional
  supplier_global_sku   : abap.char(255);  // ZSUPPLIERGLOBALSKU - AUSPEXT - Optional
  ean                   : abap.char(18);   // EAN - Optional
}
