@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project Cost Summary View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_COSTREPORTSUMMARY
  as select from zppm_hcvr1
{
  key zhcvrnum        as ReportNumber,
  key pspnr           as WBSElement,
  key prart           as ProjectType,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1cctd      as CumulativeCertifiedtoDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1civl      as CumulativeInternalValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1wip       as WIP,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1ffv       as ForecastFinalValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1ffc       as ForecastFinalCost,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1ffm       as ForecastFinalMargin,
      zhcvr1ffmp      as ForecastFinalMarginPer,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1cvtd      as CumulativeValuetoDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1pmvl      as PreviousMonthValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1cmvl      as CurrentMonthValue,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1cmtd      as CumulativeMargintoDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1pm        as PreviousMargin,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1cmm       as CurrentMonthMargin,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      zhcvr1ff        as FinishingFund,
      waerk           as CurrencyCode,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
