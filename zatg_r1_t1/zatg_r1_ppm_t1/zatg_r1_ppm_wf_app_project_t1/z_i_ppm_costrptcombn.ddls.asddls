@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Combined Figures - Turnkey & Joinery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_COSTRPTCOMBN
  as select from Z_I_PPM_COSTREPORTSUMMARY
{
  key ReportNumber,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalValue)     as ForecastFinalValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalCost)      as ForecastFinalCost,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(ForecastFinalMargin)    as ForecastFinalMargin,
      //sum(cast(ForecastFinalMarginPer as abap.dec( 5, 2 ))) as ForecastFinalMarginPer,
      //      case when sum(ForecastFinalValue) = 0
      //           then cast(0 as abap.dec(5, 2))
      //           else cast(division(cast(sum(ForecastFinalMargin) as abap.dec( 21, 2 )),cast(sum(ForecastFinalValue) as abap.dec( 21, 2 )), 6) * 100 as abap.dec(5, 2))
      //      end as ForecastFinalMarginPer,
      case when sum(ForecastFinalValue) = 0
      then cast(0 as abap.dec(5, 2))
      when division(cast(sum(ForecastFinalMargin) as abap.dec( 21, 2 )),cast(sum(ForecastFinalValue) as abap.dec( 21, 2 )), 6) * 100 > 999.99
      then cast(999.99 as abap.dec(5, 2))
      when division(cast(sum(ForecastFinalMargin) as abap.dec( 21, 2 )),cast(sum(ForecastFinalValue) as abap.dec( 21, 2 )), 6) * 100 < -999.99
      then cast(-999.99 as abap.dec(5, 2))
      else cast(division(cast(sum(ForecastFinalMargin) as abap.dec( 21, 2 )),cast(sum(ForecastFinalValue) as abap.dec( 21, 2 )), 6) * 100 as abap.dec(5, 2))
      end                         as ForecastFinalMarginPer,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CumulativeValuetoDate)  as CumulativeValuetoDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(PreviousMonthValue)     as PreviousMonthValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CurrentMonthValue)      as CurrentMonthValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CumulativeMargintoDate) as CumulativeMargintoDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(PreviousMargin)         as PreviousMargin,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(CurrentMonthMargin)     as CurrentMonthMargin,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      sum(FinishingFund)          as FinishingFund,
      CurrencyCode
}
group by
  ReportNumber,
  CurrencyCode
