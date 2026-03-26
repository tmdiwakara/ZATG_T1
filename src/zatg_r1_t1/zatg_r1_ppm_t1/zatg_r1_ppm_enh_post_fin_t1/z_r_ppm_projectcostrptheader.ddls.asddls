@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Project Cost Report Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_PPM_ProjectCostRptHeader
  as select from Z_I_PPM_PROJECTCOSTRPTHEADER

  association        to Z_I_PPM_ProjCostHeaderData    as _ProjCostHeaderData on _ProjCostHeaderData.ProjectInternalID = $projection.ProjectNumber
  association        to Z_I_PPM_REPORTSTATUS          as _ReportStatus       on _ReportStatus.ReportStatus = $projection.ReportStatus

  //ssociation to Z_I_ProjectBasicData       as _Project            on _Project.ProjectInternalID = $projection.ProjectNumber

  association [0..1] to Z_I_PPM_VALURPTSTATUSVH       as _StatusText         on $projection.ReportStatus = _StatusText.Status
  composition [0..*] of Z_I_PPM_ProjectCostHeaderItem as _HeaderItem
  composition [0..*] of Z_I_PPM_ProjectCostValuation  as _Valuation
  composition [0..*] of Z_I_PPM_ProjectCostDetail     as _CostDetail
  composition [0..*] of Z_I_PPM_ProjectCostItem       as _CostItem
  // composition [0..*] of Z_I_PPM_RptProjectCostDetail  as _RptCostDetail

{

  key ReportNumber,
      cast ( ProjectNumber as ps_s4_proj_pspnr preserving type ) as ProjectNumber,
      ReportingMonth,
      ReportStatus,
      MainContractNo,
      ClientName,
      ProjectStatus,
      ProjectManager,
      ProjectQS,
      RevisedCompletionDate,
      DelayInDays,
      ValuationDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      MainContractCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TenderMarginOnRevenue,
      TenderMarginCombined_F,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      AprvVariationCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      UnaprvVariationCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      ProjFinalAccountCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      PotFinalAccountCurrentSell,
      TenderMarginTurnkey_F,
      TenderMarginJoinery_F,
      Remarks,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TurnkeyTenderValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      JoineryTenderValue,
      ItemReport,
      TransactionCurrency,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.businessDate.at: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,

      case ReportStatus
      when '1' then 2  // Created - Positive (Green)
      when '2' then 0  // In Approval - Neutral (Grey)
      when '3' then 0  // Reviewed - Neutral (Grey)
      when '4' then 3  // Approved - Success (Green)
      when '5' then 1  // Rejected - Negative (Red)
      when '6' then 1  // Deleted - Negative (Red)
      else 0
      end                                                        as ReportStatusCriticality,

      _HeaderItem,
      _Valuation,
      _CostDetail,
      _StatusText,
      _CostItem,
      _ProjCostHeaderData,
      _ReportStatus

}

//where ReportStatus <> '6'


//where zhcvrnum = '0100005151'
