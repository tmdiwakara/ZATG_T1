@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Project Cost tem Data'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_ProjCostItemData
  as select from Z_I_PPM_ProjCostItemData

  association to parent Z_C_PPM_ProjCostHeaderData as _Header on _Header.ProjectInternalID = $projection.ProjectInternalID
  association to Z_I_PPM_LatestProjCostReport      as _Latest on $projection.ProjectInternalID = _Latest.ProjectNumber

{

  key ProjectInternalID,
  key counter,
  
      item                                                                                                                                                                                                             as Item,
      itemtext                                                                                                                                                                                                         as ItemText,
      ebeln                                                                                                                                                                                                            as PONumber,
      hierarchyLevel                                                                                                                                                                                                   as HierarchyLevel,

      ProjectExternalID,
      ProjectType,

      WBSLevel2,
      WBSLevel3,
      WBSLevel4,
      WBSLevel2Descr,
      WBSLevel3Descr,
      WBSLevel4Descr,

      //project,
      //hierarchyLevel,

      TenderCost,
      RevisedBudget,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      $projection.TotalPOCost                                                                                                                                                                                          as PotentialFinalAccountCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'

      ActualCostPO,
      ActualCostSO,

      CommitedCostPO,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (ActualCostPO+CommitedCostPO as abap.curr( 13, 2 ))                                                                                                                                                         as TotalPOCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                                                                                                                                                   as CostToComplete,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                                                                                                                                                   as ProjectedFinalCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                                                                                                                                                   as Variance,

      ''                                                                                                                                                                                                               as Remarks,

      POValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                                                                                                                                                   as UnderCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                                                                                                                                                   as OverCost,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _Latest._CostItem[1:WBSLevel2 = $projection.wbslevel2 and WBSLevel3 = $projection.wbslevel3 and WBSLevel4 = $projection.wbslevel4 and PONumber = $projection.ponumber and HierarchyLevel = $projection.hierarchylevel ].ProjectedFinalCost as PreviousTotalLiability,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast (0 as abap.curr( 13, 2 ))                                                                                                                                                                                   as MonthsMovement,



      TransactionCurrency,

      _Header

}
