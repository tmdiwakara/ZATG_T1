@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project Cost Report Workflow C. View'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define root view entity Z_C_PPM_WFPROJECTCOSTRPT
  provider contract transactional_query
  as projection on Z_R_PPM_WFPROJECTCOSTRPT
{
  key ReportNumber,
  key ProjectNumber,
  key ReportingMonth,
      Project,
      FormattedMonthYear,
      ReportStatus,
      ReportStatusDesc,
      ProjectQS,
      RemarksFromWorkflow,

      //Combine Figure
      ForecastFinalValue,
      ForecastFinalCost,
      ForecastFinalMargin,
      ForecastFinalMarginPer,
      CumulativeValuetoDate,
      PreviousMonthValue,
      CurrentMonthValue,
      CumulativeMargintoDate,
      PreviousMargin,
      CurrentMonthMargin,
      FinishingFund,

      //Joinery Figures
      ForecastFinalValue_AJ,
      ForecastFinalCost_AJ,
      ForecastFinalMargin_AJ,
      ForecastFinalMarginPer_AJ,
      CumulativeValuetoDate_AJ,
      PreviousMonthValue_AJ,
      CurrentMonthValue_AJ,
      CumulativeMargintoDate_AJ,
      PreviousMargin_AJ,
      CurrentMonthMargin_AJ,
      FinishingFund_AJ,

      //Turnkey Figures
      ForecastFinalValue_AT,
      ForecastFinalCost_AT,
      ForecastFinalMargin_AT,
      ForecastFinalMarginPer_AT,
      CumulativeValuetoDate_AT,
      PreviousMonthValue_AT,
      CurrentMonthValue_AT,
      CumulativeMargintoDate_AT,
      PreviousMargin_AT,
      CurrentMonthMargin_AT,
      FinishingFund_AT,

      //Current Month
      ForecastFinalValue_CM,
      ForecastFinalCost_CM,
      ForecastFinalMargin_CM,
      ForecastFinalMarginPer_CM,
      CumulativeValuetoDate_CM,
      PreviousMonthValue_CM,
      CurrentMonthValue_CM,
      CumulativeMargintoDate_CM,
      PreviousMargin_CM,
      CurrentMonthMargin_CM,
      FinishingFund_CM,
      TotalActualCostToDate,

      //Previous Month
      ForecastFinalValue_PM,
      ForecastFinalCost_PM,
      ForecastFinalMargin_PM,
      ForecastFinalMarginPer_PM,
      CumulativeValuetoDate_PM,
      PreviousMonthValue_PM,
      CurrentMonthValue_PM,
      CumulativeMargintoDate_PM,
      PreviousMargin_PM,
      CurrentMonthMargin_PM,
      FinishingFund_PM,

      //Post Finance - Other Info
      EffectiveCostCurrentMonth,
      EffectiveCostPreviousMonth,
      WIP,
      Accrual,

      YearMonth,
      TransactionCurrency,
      HighlightColor,

      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt

}
where
  (
       ReportStatus = '2' //In Review
    or ReportStatus = '3' //Reviwed
    or ReportStatus = '4' //Approved
  )
