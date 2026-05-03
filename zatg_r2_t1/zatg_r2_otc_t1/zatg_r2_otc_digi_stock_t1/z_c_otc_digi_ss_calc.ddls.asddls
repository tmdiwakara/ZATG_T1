@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for digital ss calc'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_OTC_DIGI_SS_CALC
  provider contract transactional_query
  as projection on Z_R_OTC_DIGI_SS_CALC
{
  key Website,
  key DigitalLocation,
  key PhysicalLocation,
  key Material,
      WeeksSaleParam,
      WeeksSaleQty,
      TotalSaleQty,
      WebsiteRegionalPct,
      StockSharingPct,
      LastChangedDate
}
