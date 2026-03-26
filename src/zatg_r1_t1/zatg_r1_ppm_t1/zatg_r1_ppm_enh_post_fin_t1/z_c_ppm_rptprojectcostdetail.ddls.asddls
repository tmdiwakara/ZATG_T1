@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost Detail'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_RptProjectCostDetail
  with parameters
    p_pcrnum     : zhcvrnum,
    p_project    : ps_pspid_edit,
    p_cutoffdate : zppmcutoffdate 
  as select from Z_I_PPM_RptProjectCostDetail( p_pcrnum: $parameters.p_pcrnum, 
                                              p_project: $parameters.p_project,
                                              p_cutoffdate: $parameters.p_cutoffdate )
{
  key ReportNumber,
  key WBSLevel2,
  key WBSLevel3,
  key WBSLevel4,
  key PONumber,

  key counter,
  key HierarchyLevel,
      WBSLevel2Descr,
      WBSLevel3Descr,
      WBSLevel4Descr,
      
      ProjectType,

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
      TransactionCurrency

      /* Associations */
      //_Header : redirected to parent Z_C_PPM_ProjectCostRptHeader
}
