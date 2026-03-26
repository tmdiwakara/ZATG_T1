@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Detail'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjectCostDetail
  as select from     zppm_ccvr                     as Cost
//    right outer join Z_I_PPM_ProjectCostDetailData as Hiery on(
//      Hiery.WBSLevel2                                                         = Cost.zccvrwbs1
//      and Hiery.WBSLevel3                                                     = Cost.zccvrwbs2
//      and Hiery.WBSLevel4                                                     = Cost.zccvrwbs3
//    )
//                                                            or(
//                                                              Hiery.WBSLevel6 = Cost.zccvrwbs1 and 
//                                                              Hiery.HierarchyLevel = 6
//                                                            )
//                                                            or(
//                                                              Hiery.WBSLevel6 = Cost.zccvrwbs2 and
//                                                              Hiery.HierarchyLevel = 6
//                                                            )
//                                                            or(
//                                                              Hiery.WBSLevel7 = Cost.zccvrwbs1 and
//                                                              Hiery.HierarchyLevel = 7
//                                                            )
                                                            

  association to parent Z_R_PPM_ProjectCostRptHeader as _Header on _Header.ReportNumber = $projection.ReportNumber

{
  key Cost.zhcvrnum                                       as ReportNumber,
  key cast(Cost.zccvrwbs1 as ps_s4_pspnr preserving type) as WBSLevel2,
  key cast(Cost.zccvrwbs2 as ps_s4_pspnr preserving type) as WBSLevel3,
  key cast(Cost.zccvrwbs3 as ps_s4_pspnr preserving type) as WBSLevel4,
  key Cost.ebeln                                          as PONumber,
  
  key Cost.sequence as counter,
     1000   as HierarchyLevel,
//
//      Hiery.WBSLevel2Descr,
//      Hiery.WBSLevel3Descr,
//      Hiery.WBSLevel4Descr,
//      Hiery.ProjectType,

      //Hiery.counter,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrtc                                        as TenderCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrrb                                        as RevisedBudget,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpfac                                      as PotentialFinalAccountCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvracpo                                      as ActualCostPO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvracso                                      as ActualCostSO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpoc                                       as CommitedCostPO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrtpc                                       as TotalPOCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrctc                                       as CostToComplete,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpfc                                       as ProjectedFinalCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrvar                                       as Variance,

      Cost.zccvrtxt                                       as Remarks,
      Cost.zccvritem                                      as Item,
      Cost.zccvritxt                                      as ItemText,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.orgwtk                                         as POValue,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvruc                                        as UnderCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvroc                                        as OverCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrptl                                       as PreviousTotalLiability,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrmm                                        as MonthsMovement,

      Cost.waerk                                          as TransactionCurrency,

      _Header
}

where _Header.ItemReport  <> 'X'
