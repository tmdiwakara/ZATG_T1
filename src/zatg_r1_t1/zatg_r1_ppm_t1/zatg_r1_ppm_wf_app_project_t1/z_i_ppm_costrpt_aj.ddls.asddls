@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Joinery Figures'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_COSTRPT_AJ
  as select from Z_I_PPM_COSTREPORTSUMMARY
{
  key ReportNumber,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalValue)                               as ForecastFinalValue_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalCost)                                as ForecastFinalCost_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalMargin)                              as ForecastFinalMargin_AJ,
      sum(cast(ForecastFinalMarginPer as abap.dec( 5, 2 ))) as ForecastFinalMarginPer_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CumulativeValuetoDate)                            as CumulativeValuetoDate_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(PreviousMonthValue)                               as PreviousMonthValue_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CurrentMonthValue)                                as CurrentMonthValue_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CumulativeMargintoDate)                           as CumulativeMargintoDate_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(PreviousMargin)                                   as PreviousMargin_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CurrentMonthMargin)                               as CurrentMonthMargin_AJ,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(FinishingFund)                                    as FinishingFund_AJ,
      CurrencyCode
}
where
  ProjectType = 'AJ'
group by
  ReportNumber,
  CurrencyCode
