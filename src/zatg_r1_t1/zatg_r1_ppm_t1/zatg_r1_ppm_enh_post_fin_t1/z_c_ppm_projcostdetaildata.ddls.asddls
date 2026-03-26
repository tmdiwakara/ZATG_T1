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
define view entity Z_C_PPM_ProjCostDetailData
  //with parameters
  //        p_date : zppmdate
  as select from Z_I_PPM_ProjectCostDetailData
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
      $projection.ProjectedFinalCost                                                       as PotentialFinalAccountCost,

      ActualCostPO,
      ActualCostSO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when ActualCostPO is null then cast (0 as abap.curr( 13, 2 ))
           else ActualCostPO
      end                                                                                  as ActualCostPO_1,

      @UI.hidden: true
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when ActualCostSO is null then cast (0 as abap.curr( 13, 2 ))
           else ActualCostSO
      end                                                                                  as ActualCostSO_1,

      @UI.hidden: true
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when CommitedCostPO is null then cast (0 as abap.curr( 13, 2 ))
           else CommitedCostPO
      end                                                                                  as CommitedCostPO_1,

      CommitedCostPO,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast ($projection.ActualCostPO_1+$projection.CommitedCostPO_1 as abap.curr( 13, 2 )) as TotalPOCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                       as CostToComplete,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      $projection.TotalPOCost+ $projection.ActualCostSO_1                                  as ProjectedFinalCost,
      //cast (0 as abap.curr( 13, 2 )) as ProjectedFinalCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                       as Variance,

      ''                                                                                   as Remarks,

      TransactionCurrency,

      _Header



}
