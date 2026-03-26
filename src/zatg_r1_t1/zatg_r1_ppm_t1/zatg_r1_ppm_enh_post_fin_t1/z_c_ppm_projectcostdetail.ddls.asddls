@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost Detail'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjectCostDetail
  as projection on Z_I_PPM_ProjectCostDetail
{
  key ReportNumber,
  key WBSLevel2,
  key WBSLevel3,
  key WBSLevel4,
  key PONumber,

  key counter,
    HierarchyLevel,
//      WBSLevel2Descr,
//      WBSLevel3Descr,
//      WBSLevel4Descr,
      
//      ProjectType,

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

      /* Associations */
      _Header : redirected to parent Z_C_PPM_ProjectCostRptHeader
}
