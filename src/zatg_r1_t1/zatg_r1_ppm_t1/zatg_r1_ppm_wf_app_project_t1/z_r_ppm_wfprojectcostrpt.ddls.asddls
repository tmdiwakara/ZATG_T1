/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_PPM_WFPROJECTCOSTRPT    ---------------------------------*
*CDS Description : Project Cost Report Workflow  Root View --------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250227     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project Cost Report Workflow root view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_PPM_WFPROJECTCOSTRPT
  as select from    Z_I_PPM_COSTREPORTHEADER as Header
    left outer join Z_I_PPM_COSTRPTCOMBN     as _CombFig   on Header.ReportNumber = _CombFig.ReportNumber
    left outer join Z_I_PPM_COSTRPT_AJ       as _Joinery   on Header.ReportNumber = _Joinery.ReportNumber
    left outer join Z_I_PPM_COSTRPT_AT       as _Turnkey   on Header.ReportNumber = _Turnkey.ReportNumber
    left outer join Z_I_PPM_COSTRPTCOMBN     as _CM        on Header.ReportNumber = _CM.ReportNumber
    left outer join Z_I_PPM_COSTREPORTHEADER as _PrevMonth on  Header.YearMonth_Prev = _PrevMonth.YearMonth
                                                           and Header.Project        = _PrevMonth.Project
                                                           and _PrevMonth.ReportStatus   <> '6'  // 2.2.2026 HYPERCARE Fix. Filtered Deleted Reports
    left outer join Z_I_PPM_COSTRPT_AT       as _PM        on _PrevMonth.ReportNumber = _PM.ReportNumber
    left outer join Z_I_CA_MONTHNAME         as _MonthName on  _MonthName.Language      = $session.system_language
                                                           and _MonthName.CalendarMonth = substring( cast( Header.ReportingMonth as abap.char(8)), 5, 2 )
  association [1] to Z_I_CA_PARAMETER as _Post_Fin on  _Post_Fin.RicefID    = 'EPPM-WF-PPM-W0004'
                                                   and _Post_Fin.ActionCode = 'POST_FIN'
                                                   and _Post_Fin.PropSeq    = '0001'
{
  key Header.ReportNumber,
  key cast( Header.ProjectNumber as char8 )                                                                                                    as ProjectNumber,
  key Header.ReportingMonth,
      cast(Header.Project as char24)                                                                                                           as Project,
      concat(_MonthName.MonthShortName, concat('-', substring(cast(Header.ReportingMonth as abap.char(8)), 1, 4)))                             as FormattedMonthYear,
      Header.YearMonth_Prev,
      Header.YearMonth_Next,
      Header.ReportStatus,
      Header.ReportStatusDesc,
      Header.MainContractNo,
      Header.ClientName,
      Header.ProjectStatus,
      Header.ProjectManager,
      Header.ProjectQS,
      Header.RevisedCompletionDate,
      Header.DelayInDays,
      Header.ValuationDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.MainContractCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.TenderMarginOnRevenue,
      Header.TenderMarginCombined_F,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.AprvVariationCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.UnaprvVariationCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.ProjFinalAccountCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.PotFinalAccountCurrentSell,
      Header.TenderMarginTurnkey_F,
      Header.TenderMarginJoinery_F,
      Header.Remarks,
      Header.RemarksFromWorkflow,
      Header.FinanceDocumentNumber,

      Header.CompanyCode,
      Header.ProjectDescription,
      Header.TransactionCurrency,

      //Combine Figure
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.ForecastFinalValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.ForecastFinalCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.ForecastFinalMargin,
      _CombFig.ForecastFinalMarginPer,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.CumulativeValuetoDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.PreviousMonthValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.CurrentMonthValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.CumulativeMargintoDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.PreviousMargin,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.CurrentMonthMargin,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CombFig.FinishingFund,

      //Joinery Figures
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.ForecastFinalValue_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.ForecastFinalCost_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.ForecastFinalMargin_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.ForecastFinalMarginPer_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.CumulativeValuetoDate_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.PreviousMonthValue_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.CurrentMonthValue_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.CumulativeMargintoDate_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.PreviousMargin_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.CurrentMonthMargin_AJ,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Joinery.FinishingFund_AJ,

      //Turnkey Figures
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.ForecastFinalValue_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.ForecastFinalCost_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.ForecastFinalMargin_AT,
      _Turnkey.ForecastFinalMarginPer_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.CumulativeValuetoDate_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.PreviousMonthValue_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.CurrentMonthValue_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.CumulativeMargintoDate_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.PreviousMargin_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.CurrentMonthMargin_AT,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Turnkey.FinishingFund_AT,

      //Post Finance - Current Month
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.ForecastFinalValue                                                                                                                   as ForecastFinalValue_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.ForecastFinalCost                                                                                                                    as ForecastFinalCost_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.ForecastFinalMargin                                                                                                                  as ForecastFinalMargin_CM,
      _CM.ForecastFinalMarginPer                                                                                                               as ForecastFinalMarginPer_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.CumulativeValuetoDate                                                                                                                as CumulativeValuetoDate_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.PreviousMonthValue                                                                                                                   as PreviousMonthValue_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.CurrentMonthValue                                                                                                                    as CurrentMonthValue_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.CumulativeMargintoDate                                                                                                               as CumulativeMargintoDate_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.PreviousMargin                                                                                                                       as PreviousMargin_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.CurrentMonthMargin                                                                                                                   as CurrentMonthMargin_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.FinishingFund                                                                                                                        as FinishingFund_CM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _CM.ForecastFinalValue                                                                                                                   as TotalActualCostToDate, // Update Logic here

      //Post Finance - Previous Month
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.ForecastFinalValue_AT                                                                                                                as ForecastFinalValue_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.ForecastFinalCost_AT                                                                                                                 as ForecastFinalCost_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.ForecastFinalMargin_AT                                                                                                               as ForecastFinalMargin_PM,
      _PM.ForecastFinalMarginPer_AT                                                                                                            as ForecastFinalMarginPer_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.CumulativeValuetoDate_AT                                                                                                             as CumulativeValuetoDate_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.PreviousMonthValue_AT                                                                                                                as PreviousMonthValue_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.CurrentMonthValue_AT                                                                                                                 as CurrentMonthValue_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.CumulativeMargintoDate_AT                                                                                                            as CumulativeMargintoDate_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.PreviousMargin_AT                                                                                                                    as PreviousMargin_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.CurrentMonthMargin_AT                                                                                                                as CurrentMonthMargin_PM,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _PM.FinishingFund_AT                                                                                                                     as FinishingFund_PM,

      //Post Finance - Other Info
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(_CM.ForecastFinalMargin as zdec13_2 ) - ( cast( _CM.ForecastFinalMargin as zdec13_2 ) * ( _CM.ForecastFinalMarginPer / 100))        as EffectiveCostCurrentMonth,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(_PM.ForecastFinalValue_AT as zdec13_2 ) - ( cast( _PM.ForecastFinalValue_AT as zdec13_2 ) * ( _PM.ForecastFinalMarginPer_AT / 100)) as EffectiveCostPreviousMonth,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
          when cast(_CM.ForecastFinalValue as zdec13_2) > cast(_PM.ForecastFinalValue_AT as zdec13_2 ) - ( cast( _PM.ForecastFinalValue_AT as zdec13_2 ) * ( _PM.ForecastFinalMarginPer_AT / 100))
              then cast(_CM.ForecastFinalValue as zdec13_2) - cast(_PM.ForecastFinalValue_AT as zdec13_2 ) - ( cast( _PM.ForecastFinalValue_AT as zdec13_2 ) * ( _PM.ForecastFinalMarginPer_AT / 100))
             else 0
      end                                                                                                                                      as WIP,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
          when cast(_CM.ForecastFinalValue as zdec13_2) < cast(_PM.ForecastFinalValue_AT as zdec13_2 ) - ( cast( _PM.ForecastFinalValue_AT as zdec13_2 ) * ( _PM.ForecastFinalMarginPer_AT / 100))
              then cast(_PM.ForecastFinalValue_AT as zdec13_2 ) - ( cast( _PM.ForecastFinalValue_AT as zdec13_2 ) * ( _PM.ForecastFinalMarginPer_AT / 100)) - cast(_CM.ForecastFinalValue as zdec13_2)
             else 0
      end                                                                                                                                      as Accrual,

      case Header.ReportStatus
      when '2' then 'Indication17' //In Review
      when '3' then 'Indication18' //Reviwed
      when '4' then 'Indication19' //Approved
      else 'None'
      end                                                                                                                                      as HighlightColor,

      Header.YearMonth,

      //Quantity Surveyor
      Header.QSEmailAddress,
      Header.QSPersonFullName,

      //Post Finance Info
      case
        when _Post_Fin.PropName1 = 'DEBIT_GLACCOUNT' then _Post_Fin.PropertyVal1
        else ''
      end                                                                                                                                      as DebitGlaccount,

      case
        when _Post_Fin.PropName2 = 'CREDIT_GLACCOUNT' then _Post_Fin.PropertyVal2
        else ''
      end                                                                                                                                      as CreditGlaccount,

      @Semantics.user.createdBy: true
      Header.CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      Header.CreatedAt,
      @Semantics.user.lastChangedBy: true
      Header.LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      Header.LastChangedAt,
      Header.CreatedByFullName,
      Header.LastChangedByFullName
}
where
  Header.ReportStatus <> '6' and  // 2.2.2026 HYPERCARE Fix. Filtered Deleted Reports
  Header.TransactionCurrency is not initial
