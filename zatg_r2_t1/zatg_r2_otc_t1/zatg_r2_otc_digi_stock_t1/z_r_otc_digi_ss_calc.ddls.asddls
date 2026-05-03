@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for digital ss calculation'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_DIGI_SS_CALC
  as select from zotc_digi_ss_cal
{
  key website              as Website,
  key digital_location     as DigitalLocation,
  key physical_location    as PhysicalLocation,
  key material             as Material,
      weeks_sale_param     as WeeksSaleParam,
      weeks_sale_qty       as WeeksSaleQty,
      total_sale_qty       as TotalSaleQty,
      website_regional_pct as WebsiteRegionalPct,
      stock_sharing_pct    as StockSharingPct,
      last_changed_date    as LastChangedDate
}
