@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for project cost detail data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_RptCostDetailData
with parameters
        p_project : ps_pspid_edit,
        p_cutoffdate : char8
as select from Z_T_PPM_PROJECTHIERACHYTAB(p_project: $parameters.p_project)

association to Z_I_PPM_P_ACT_COST as _ActualCost on _ActualCost.WBSElement = $projection.wbsinternalid and _ActualCost.ProjectExternalID = $projection.ProjectExternalID
association to Z_I_PPM_RevisedBudget as _RevisedBudget on _RevisedBudget.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_PPM_TenderCost as _TenderCost on _TenderCost.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_PPM_COM_COST_PO as _COMMITEDCOST_PO on _COMMITEDCOST_PO.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_ProjectBasicData as _Project on _Project.ProjectExternalID = $projection.ProjectExternalID

{
//    counter,
//    nodeid,
//    nodetype,
//    hierarchylevel,
//    parentcounter,
//    parentnodeid,

    key project as ProjectInternalID,
    key counter,
    
    nodeid as NodeID,
    parentnodeid as ParentNodeID,
    
    case when hierarchylevel = 2 or hierarchylevel = -1 or hierarchylevel = -2 then wbsinternalid else '00000000' end as WBSLevel2,
    case when hierarchylevel = 3 then wbsinternalid else '00000000' end as WBSLevel3,
    case when hierarchylevel = 4 then wbsinternalid else '00000000' end as WBSLevel4,
    case when hierarchylevel = -1 then wbsinternalid else '00000000' end as WBSLevel6,
    case when hierarchylevel = -2 then wbsinternalid else '00000000' end as WBSLevel7,
    
    
    case when hierarchylevel = 2 then description else null end as WBSLevel2Descr,
    case when hierarchylevel = 3 then description else null end as WBSLevel3Descr,
    case when hierarchylevel = 4 or hierarchylevel = -1 or hierarchylevel = -2  then description else null end as WBSLevel4Descr,
    projecttype as ProjectType,
    //case when hierarchylevel = 6 then description else null end as WBSLevel6Descr,
    
    project,
    project as ProjectExternalID,

    hierarchylevel as HierarchyLevel,
    description,
    projectdescription,
    projectobjectnumber,
    wbselement,
    wbsinternalid,

    
    wbselementdescription,
    wbselementobjectnumber,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _ActualCost(p_project:$parameters.p_project , p_date:$parameters.p_cutoffdate).ActualCostPO,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _ActualCost(p_project:$parameters.p_project , p_date:$parameters.p_cutoffdate).ActualCostSO,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _RevisedBudget.RevisedBudget,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _TenderCost.TenderCost,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _COMMITEDCOST_PO(p_date:$parameters.p_cutoffdate).CommitedCostPO ,
  case when _Project.ProjectCurrency is initial or _Project.ProjectCurrency is null then cast('AED' as waers) else _Project.ProjectCurrency end as TransactionCurrency
    
}
