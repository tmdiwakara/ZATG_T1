@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Fixed Exch. Rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #MASTER
}
@Metadata.allowExtensions: true
define root view entity Z_C_CA_FIXEDEXCHRATE
  provider contract transactional_query
  as projection on Z_R_CA_FIXEDEXCHRATE
{
  key season,
  key FromCurrency,
  key ToCurrency,
  key ValidFromDate,
      Exch_rate,
      ValidToDate,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
