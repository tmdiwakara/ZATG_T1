@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Exchange Rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}

define root view entity Z_R_RTR_AVG_EXCHANGE_RATE
  as select from I_ExchangeRateRawData        as _ExchangeRateRawData
    inner join   I_ExchangeRateFactorsRawData as _EXCHANGERATEFACTORSRAWDATA on  _ExchangeRateRawData.ExchangeRateType = _EXCHANGERATEFACTORSRAWDATA.ExchangeRateType
                                                                             and _ExchangeRateRawData.SourceCurrency   = _EXCHANGERATEFACTORSRAWDATA.SourceCurrency
                                                                             and _ExchangeRateRawData.TargetCurrency   = _EXCHANGERATEFACTORSRAWDATA.TargetCurrency
{

  key _ExchangeRateRawData.ExchangeRateType,
  key _ExchangeRateRawData.SourceCurrency,
  key _ExchangeRateRawData.TargetCurrency,
  key _ExchangeRateRawData.ValidityStartDate,
      cast((_ExchangeRateRawData.ExchangeRate / _EXCHANGERATEFACTORSRAWDATA.NumberOfTargetCurrencyUnits ) as abap.dec( 9, 5 )) as ExchangeRate,
      _ExchangeRateRawData.NumberOfSourceCurrencyUnits,
      _ExchangeRateRawData.NumberOfTargetCurrencyUnits
}
where
      _ExchangeRateRawData.ExchangeRateType  = 'M'
  and _ExchangeRateRawData.SourceCurrency    = 'AED'
  and _ExchangeRateRawData.ValidityStartDate = $session.system_date

//  and NumberOfSourceCurrencyUnits = 1
//  and NumberOfTargetCurrencyUnits = 1
