@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for project cost detail data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_RPTCOSTTOPHIERLEVELS
  with parameters
    p_project    : ps_pspid_edit,
    p_cutoffdate : zppmcutoffdate
  as select from Z_I_PPM_RptCostDetailData(p_project: $parameters.p_project, p_cutoffdate: $parameters.p_cutoffdate ) as _costdetail
  left outer join Z_I_PPM_RPTCOSTSUMLOWERHIER(p_project: $parameters.p_project, p_cutoffdate: $parameters.p_cutoffdate ) as _costsum
    on _costdetail.ProjectExternalID = _costsum.ProjectExternalID
    and _costdetail.NodeID = _costsum.NodeID
{
  key _costdetail.ProjectInternalID,
  key _costdetail.counter,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  coalesce(_costdetail.ActualCostPO, cast( 0 as abap.curr( 23, 2 ) ) ) + coalesce(_costsum.ActualCostPO, cast( 0 as abap.curr( 23, 2 ) ) ) as ActualCostPO,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  coalesce(_costdetail.ActualCostSO, cast( 0 as abap.curr( 23, 2 ) ) ) + coalesce(_costsum.ActualCostSO, cast( 0 as abap.curr( 23, 2 ) ) ) as ActualCostSO,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  coalesce(_costdetail.RevisedBudget, cast( 0 as abap.curr( 23, 2 ) ) ) + coalesce(_costsum.RevisedBudget, cast( 0 as abap.curr( 23, 2 ) ) ) as RevisedBudget,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  coalesce(_costdetail.TenderCost, cast( 0 as abap.curr( 23, 2 ) ) ) + coalesce(_costsum.TenderCost, cast( 0 as abap.curr( 23, 2 ) ) ) as TenderCost,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  coalesce(_costdetail.CommitedCostPO, cast( 0 as abap.curr( 23, 2 ) ) ) + coalesce(_costsum.CommitedCostPO, cast( 0 as abap.curr( 23, 2 ) ) ) as CommitedCostPO,

  _costdetail.TransactionCurrency,
  _costdetail.NodeID,
  _costdetail.ParentNodeID,
  _costdetail.WBSLevel2,
  _costdetail.WBSLevel3,
  _costdetail.WBSLevel4,
  _costdetail.WBSLevel6,
  _costdetail.WBSLevel7,
  _costdetail.WBSLevel2Descr,
  _costdetail.WBSLevel3Descr,
  _costdetail.WBSLevel4Descr,
  _costdetail.ProjectType,
  _costdetail.project,
  _costdetail.ProjectExternalID,
  _costdetail.HierarchyLevel,
  _costdetail.description,
  _costdetail.projectdescription,
  _costdetail.projectobjectnumber,
  _costdetail.wbselement,
  _costdetail.wbsinternalid,
  _costdetail.wbselementdescription,
  _costdetail.wbselementobjectnumber
}
where
      _costdetail.HierarchyLevel between 2 and 4 or _costdetail.HierarchyLevel < 0
