@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost Report Header'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PPM_ProjectCostRptHeader
  provider contract transactional_query
  as projection on Z_R_PPM_ProjectCostRptHeader
{
  key ReportNumber,
      ProjectNumber,
      @Semantics.calendar.month: true
      ReportingMonth,
      _ProjCostHeaderData.ProjectExternalID,
      _ProjCostHeaderData.ProjectInternalID,
      _ProjCostHeaderData.ProjectName,
      @ObjectModel.text.element: ['Description']
      ReportStatus,
      MainContractNo,
      ClientName,
      ProjectStatus,
      _ProjCostHeaderData.ProjectStatusDescr,
      ProjectManager,
      ProjectQS,
      _ProjCostHeaderData.ProjectManagerDescr,
      _ProjCostHeaderData.ProjectQSDescr,
      RevisedCompletionDate,
      DelayInDays,
      ValuationDate,
      MainContractCurrentSell,
      TenderMarginOnRevenue,
      TenderMarginCombined_F,
      AprvVariationCurrentSell,
      UnaprvVariationCurrentSell,
      ProjFinalAccountCurrentSell,
      PotFinalAccountCurrentSell,
      TenderMarginTurnkey_F,
      TenderMarginJoinery_F,
      Remarks,
      TurnkeyTenderValue,
      JoineryTenderValue,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      _ProjCostHeaderData.ContractName,
      _ProjCostHeaderData.CustomerPurchaseOrderDate,
      _ProjCostHeaderData.RequestedDeliveryDate,
      _ProjCostHeaderData.MainContractTenderValue,
      
      _ReportStatus.Description,
      TransactionCurrency,
      ItemReport,
      ReportStatusCriticality,
      /* Associations */
      _HeaderItem : redirected to composition child Z_C_PPM_ProjectCostHeaderItem,
      _Valuation  : redirected to composition child Z_C_PPM_ProjectCostValuation,
      _CostDetail : redirected to composition child Z_C_PPM_ProjectCostDetail,
      _CostItem   : redirected to composition child Z_C_PPM_ProjectCostItem
}
