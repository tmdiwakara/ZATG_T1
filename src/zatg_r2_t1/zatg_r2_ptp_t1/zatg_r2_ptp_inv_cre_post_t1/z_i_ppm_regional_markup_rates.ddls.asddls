@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR: Regional Markup Percentage Rates'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ppm_regional_markup_rates
  as select from zrtr_mu_per
{
  key from_date as ValidFromDate,
  key to_date as ValidToDate,
  key from_region as FromRegion,
  key to_region as ToRegion,
      markup_per as MarkupPercentage,
      //currency as Currency,
      created_by as CreatedBy,
      created_at as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
