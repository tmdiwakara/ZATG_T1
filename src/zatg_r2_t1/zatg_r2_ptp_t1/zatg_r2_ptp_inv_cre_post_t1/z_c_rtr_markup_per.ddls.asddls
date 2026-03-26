@EndUserText.label: 'Maintain RTR Markup Percentages'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_RTR_MARKUP_PER
  as projection on Z_I_RTR_MARKUP_PER
{
  key FromDate,
  key ToDate,
  key FromRegion,
  key ToRegion,
  MarkupPer,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _RtrMarkupPercentAll : redirected to parent Z_C_RTR_MARKUP_PER_S
  
}
