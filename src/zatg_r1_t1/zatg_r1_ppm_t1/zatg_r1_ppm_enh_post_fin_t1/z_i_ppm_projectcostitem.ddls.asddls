@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjectCostItem

  as select from Z_T_PPM_ProjectCostItem as Cost

  association to parent Z_R_PPM_ProjectCostRptHeader as _Header on _Header.ReportNumber = $projection.ReportNumber
  association to I_WBSElementData_2                  as wbs     on wbs.WBSElementInternalID = Cost.zccvrwbs1
                                                                or wbs.WBSElementInternalID = Cost.zccvrwbs2
                                                                or wbs.WBSElementInternalID = Cost.zccvrwbs3
{
  key Cost.zhcvrnum                                                    as ReportNumber,
  key cast(Cost.zccvrwbs1 as ps_s4_pspnr preserving type)              as WBSLevel2,
  key cast(Cost.zccvrwbs2 as ps_s4_pspnr preserving type)              as WBSLevel3,
  key cast(Cost.zccvrwbs3 as ps_s4_pspnr preserving type)              as WBSLevel4,
  key Cost.ebeln                                                       as PONumber,
  key counter,

   key   hierarchylevel                                                   as HierarchyLevel,

      case when hierarchylevel = 2 then wbs.WBSDescription else '' end as WBSLevel2Descr,
      case when hierarchylevel = 3 then wbs.WBSDescription else '' end as WBSLevel3Descr,
      case when hierarchylevel = 4 then wbs.WBSDescription when hierarchylevel = 6 then '' when hierarchylevel = 7 then '' else '' end as WBSLevel4Descr,
      case when hierarchylevel = 6 then wbs.WBSDescription else '' end as WBSLevel6Descr,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrtc                                                     as TenderCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrrb                                                     as RevisedBudget,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpfac                                                   as PotentialFinalAccountCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvracpo                                                   as ActualCostPO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvracso                                                   as ActualCostSO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpoc                                                    as CommitedCostPO,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrtpc                                                    as TotalPOCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrctc                                                    as CostToComplete,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrpfc                                                    as ProjectedFinalCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrvar                                                    as Variance,

      Cost.zccvrtxt                                                    as Remarks,
      Cost.zccvritem                                                   as Item,
      Cost.zccvritxt                                                   as ItemText,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.orgwtk                                                      as POValue,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvruc                                                     as UnderCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvroc                                                     as OverCost,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrptl                                                    as PreviousTotalLiability,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Cost.zccvrmm                                                     as MonthsMovement,

      Cost.waerk                                                       as TransactionCurrency,

      _Header

}
where _Header.ItemReport  = 'X'
