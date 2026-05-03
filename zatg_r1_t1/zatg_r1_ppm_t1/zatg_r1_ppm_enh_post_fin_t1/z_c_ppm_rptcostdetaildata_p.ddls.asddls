@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for project cost detail data'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_RPTCOSTDETAILDATA_P
  with parameters
    p_project    : ps_pspid_edit,
    p_cutoffdate : zppmcutoffdate
  as select from Z_I_PPM_RPTCOSTTOPHIERLEVELS(p_project: $parameters.p_project, p_cutoffdate: $parameters.p_cutoffdate) as CostLevels
    inner join   Z_C_PPM_ProjCostHeaderData                                                                             as CostHeader on CostHeader.ProjectExternalID = CostLevels.ProjectExternalID
{
  key CostLevels.ProjectInternalID,
  key CostLevels.counter,

      CostLevels.ProjectExternalID,

      CostLevels.WBSLevel2,
      CostLevels.WBSLevel3,
      CostLevels.WBSLevel4,
      CostLevels.WBSLevel2Descr,
      CostLevels.WBSLevel3Descr,
      CostLevels.WBSLevel4Descr,
      CostLevels.ProjectType,
      CostLevels.HierarchyLevel,
      CostLevels.TenderCost,
      CostLevels.RevisedBudget,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      $projection.TotalPOCost                                                                as PotentialFinalAccountCost,

      CostLevels.ActualCostPO,
      CostLevels.ActualCostSO,

      @Consumption.hidden: true
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when CostLevels.ActualCostPO is null then cast (0 as abap.curr( 13, 2 ))
           else CostLevels.ActualCostPO
      end                                                                                    as ActualCostPO_1,

      @Consumption.hidden: true
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when CostLevels.ActualCostSO is null then cast (0 as abap.curr( 13, 2 ))
           else CostLevels.ActualCostSO
      end                                                                                    as ActualCostSO_1,

      @Consumption.hidden: true
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when CostLevels.CommitedCostPO is null then cast (0 as abap.curr( 13, 2 ))
           else CostLevels.CommitedCostPO
      end                                                                                    as CommitedCostPO_1,

      CostLevels.CommitedCostPO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast ($projection.ActualCostPO_1 + $projection.CommitedCostPO_1 as abap.curr( 13, 2 )) as TotalPOCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                         as CostToComplete,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      $projection.TotalPOCost + $projection.ActualCostSO_1                                   as ProjectedFinalCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                         as Variance,

      ''                                                                                     as Remarks,

      CostHeader.TransactionCurrency
}
