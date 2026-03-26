@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Detail'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_RptProjectCostDetail
  with parameters
    p_pcrnum     : zhcvrnum,
    p_project    : ps_pspid_edit,
    p_cutoffdate : zppmcutoffdate

  as select from     zppm_ccvr                                              as Cost
    right outer join Z_I_PPM_RPTCOSTDETAIL(p_report: $parameters.p_pcrnum ) as Hiery on(
      Hiery.WBSLevel2     = Cost.zccvrwbs1
      and Hiery.WBSLevel3 = Cost.zccvrwbs2
      and Hiery.WBSLevel4 = Cost.zccvrwbs3
    )
  association to Z_I_PPM_P_ACT_COST    as _ActualCost      on  _ActualCost.WBSElement        = $projection.wbsinternalid
                                                           and _ActualCost.ProjectExternalID = $projection.ProjectExternalID
  association to Z_I_PPM_RevisedBudget as _RevisedBudget   on  _RevisedBudget.WBSElementInternalID = $projection.wbsinternalid
  association to Z_I_PPM_TenderCost    as _TenderCost      on  _TenderCost.WBSElementInternalID = $projection.wbsinternalid
  association to Z_I_PPM_COM_COST_PO   as _COMMITEDCOST_PO on  _COMMITEDCOST_PO.WBSElementInternalID = $projection.wbsinternalid
  association to Z_I_ProjectBasicData  as _Project         on  _Project.ProjectExternalID = $projection.ProjectExternalID

{
  key Cost.zhcvrnum                                       as ReportNumber,
  key cast(Cost.zccvrwbs1 as ps_s4_pspnr preserving type) as WBSLevel2,
  key cast(Cost.zccvrwbs2 as ps_s4_pspnr preserving type) as WBSLevel3,
  key cast(Cost.zccvrwbs3 as ps_s4_pspnr preserving type) as WBSLevel4,
  key Cost.ebeln                                          as PONumber,

  key Hiery.counter,
  key Hiery.HierarchyLevel                                as HierarchyLevel,

      Hiery.WBSLevel2Descr,
      Hiery.WBSLevel3Descr,
      Hiery.WBSLevel4Descr,
      Hiery.ProjectType,

      Hiery.ProjectExternalID,
      Hiery.wbsinternalid,

      //Hiery.counter,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrtc                                        as TenderCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrrb                                        as RevisedBudget,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpfac                                      as PotentialFinalAccountCost,
      // Actual Cost PO and SO are calcculated based on the cutoff date
//      @Semantics.amount.currencyCode: 'TransactionCurrency'
//      Cost.zccvracpo                                      as ActualCostPO,

//      @Semantics.amount.currencyCode: 'TransactionCurrency'
//      Cost.zccvracso                                      as ActualCostSO,

//      @Semantics.amount.currencyCode: 'TransactionCurrency'
//      Cost.zccvrpoc                                       as CommitedCostPO,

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

      @Semantics.amount.currencyCode : 'TransactionCurrency'
      _ActualCost(p_project:$parameters.p_project , p_date:$parameters.p_cutoffdate).ActualCostPO,
      @Semantics.amount.currencyCode : 'TransactionCurrency'
      _ActualCost(p_project:$parameters.p_project , p_date:$parameters.p_cutoffdate).ActualCostSO,
       @Semantics.amount.currencyCode : 'TransactionCurrency'
      _COMMITEDCOST_PO(p_date:$parameters.p_cutoffdate).CommitedCostPO


}

where
  Cost.zhcvrnum = $parameters.p_pcrnum
