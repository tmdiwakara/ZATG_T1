/*------------------------------------------------------------------------*
*                      CDS Abstract Entity                                *
*-------------------------------------------------------------------------*
*Object Name : Z_A_PTP_SITEWISE_MAT_EXCEL                                 *
*Description : SiteWise Material Update - Excel Upload Structure (5 cols) *
*-------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*-------------------------------------------------------------------------*
* 5 Columns: Variant Material, Site/Plant, MRP controller,                *
*            Country Code, Rounding Profile                                *
*------------------------------------------------------------------------*/
@EndUserText.label: 'SiteWise Material Update - Excel Structure'
define abstract entity Z_A_PTP_SITEWISE_MAT_EXCEL
{
  variant_material  : matnr;           // Variant Material - Mandatory
  site_plant        : werks_d;         // Site/Plant - Mandatory
  mrp_controller    : dispo;           // MRP controller - Optional
  country_code      : land1;           // Country Code - Optional
  rounding_profile  : abap.char(4);    // Rounding Profile - Optional
}
