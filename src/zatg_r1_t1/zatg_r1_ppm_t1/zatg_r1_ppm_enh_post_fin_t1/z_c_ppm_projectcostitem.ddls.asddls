@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for Project Cost Item'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjectCostItem
  as projection on Z_I_PPM_ProjectCostItem
{
  key ReportNumber,
  key WBSLevel2,
  key WBSLevel3,
  key WBSLevel4,
  key PONumber,
  key counter,
  key      HierarchyLevel,
  
      WBSLevel2Descr,
      WBSLevel3Descr,
      WBSLevel4Descr,
      TenderCost,
      RevisedBudget,
      PotentialFinalAccountCost,
      ActualCostPO,
      ActualCostSO,
      CommitedCostPO,
      TotalPOCost,
      CostToComplete,
      ProjectedFinalCost,
      Variance,
      Remarks,
      Item,
      ItemText,
      POValue,
      UnderCost,
      OverCost,
      PreviousTotalLiability,
      MonthsMovement,
      TransactionCurrency,

      _Header : redirected to parent Z_C_PPM_ProjectCostRptHeader
}
