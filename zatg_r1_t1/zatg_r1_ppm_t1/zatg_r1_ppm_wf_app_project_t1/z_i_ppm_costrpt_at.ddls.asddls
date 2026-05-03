@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Turnkey Figures'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_COSTRPT_AT
  as select from Z_I_PPM_COSTREPORTSUMMARY
{
  key ReportNumber,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalValue)                               as ForecastFinalValue_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalCost)                                as ForecastFinalCost_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalMargin)                              as ForecastFinalMargin_AT,
      sum(cast(ForecastFinalMarginPer as abap.dec( 5, 2 ))) as ForecastFinalMarginPer_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CumulativeValuetoDate)                            as CumulativeValuetoDate_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(PreviousMonthValue)                               as PreviousMonthValue_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CurrentMonthValue)                                as CurrentMonthValue_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CumulativeMargintoDate)                           as CumulativeMargintoDate_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(PreviousMargin)                                   as PreviousMargin_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CurrentMonthMargin)                               as CurrentMonthMargin_AT,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(FinishingFund)                                    as FinishingFund_AT,
      CurrencyCode
}
where
  ProjectType = 'AT'
group by
  ReportNumber,
  CurrencyCode
