@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for project cost detail data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_RPTCOSTSUMLOWERHIER
  with parameters
    p_project    : ps_pspid_edit,
    p_cutoffdate : zppmcutoffdate
  as select from Z_I_PPM_RptCostDetailData(p_project: $parameters.p_project, p_cutoffdate: $parameters.p_cutoffdate )
{


  ProjectExternalID  ,
  ParentNodeID as NodeID,

  @Semantics.amount.currencyCode : 'TransactionCurrency'
  sum(ActualCostPO)   as ActualCostPO,
  @Semantics.amount.currencyCode : 'TransactionCurrency'
  sum(ActualCostSO)   as ActualCostSO,

  @Semantics.amount.currencyCode : 'TransactionCurrency'
  sum(RevisedBudget)  as RevisedBudget,
  @Semantics.amount.currencyCode : 'TransactionCurrency'
  sum(TenderCost)     as TenderCost,
  @Semantics.amount.currencyCode : 'TransactionCurrency'
  sum(CommitedCostPO) as CommitedCostPO,
  TransactionCurrency

}
where
     (ParentNodeID is not null
  or ParentNodeID is not initial
  ) and HierarchyLevel > 4
group by
  ProjectExternalID,
  ParentNodeID,
  TransactionCurrency
