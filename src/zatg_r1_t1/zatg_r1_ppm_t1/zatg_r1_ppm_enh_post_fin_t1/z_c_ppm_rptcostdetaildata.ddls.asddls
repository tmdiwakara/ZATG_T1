@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost Detail'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_RptCostDetailData
  with parameters
    p_project : ps_pspid_edit,
    p_cutoffdate : char8
  as select from Z_I_PPM_RptCostDetailData( p_project : $parameters.p_project , p_cutoffdate : $parameters.p_cutoffdate ) 
  association to parent Z_C_PPM_ProjCostHeaderData as _Header on _Header.ProjectInternalID = $projection.ProjectInternalID
{
  key ProjectInternalID,
  key counter,

      ProjectExternalID,

      WBSLevel2,
      WBSLevel3,
      WBSLevel4,
      //WBSLevel6,
      //WBSLevel7,
      WBSLevel2Descr,
      WBSLevel3Descr,
      WBSLevel4Descr,
      ProjectType,

      //project,
      HierarchyLevel,

      TenderCost,
      RevisedBudget,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      $projection.TotalPOCost                                  as PotentialFinalAccountCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'

      ActualCostPO,
      ActualCostSO,

      CommitedCostPO,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (ActualCostPO+CommitedCostPO as abap.curr( 13, 2 )) as TotalPOCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                           as CostToComplete,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      $projection.TotalPOCost+ ActualCostSO                    as ProjectedFinalCost,
      //cast (0 as abap.curr( 13, 2 )) as ProjectedFinalCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                           as Variance,

      ''                                                       as Remarks,

      TransactionCurrency,

      _Header
}
