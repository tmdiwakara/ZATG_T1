@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumtion view for Exchange Rate'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_RTR_AVG_EXCHANGE_RATE
  as select from Z_R_RTR_AVG_EXCHANGE_RATE
{

  key SourceCurrency    as FromCurrencyCode,
  key TargetCurrency    as ToCurrencyCode,
  key ValidityStartDate as EffectiveDate,
      ExchangeRate      as Rate
}
