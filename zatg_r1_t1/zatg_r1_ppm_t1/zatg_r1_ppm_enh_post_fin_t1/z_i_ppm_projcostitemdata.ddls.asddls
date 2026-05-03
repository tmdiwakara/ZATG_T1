@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjCostItemData 
as select from Z_T_PPM_WBSITEMHIERACHY

association to Z_I_PPM_ActualCost_PO as _ActualCost_PO on _ActualCost_PO.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_PPM_ActualCost_SO as _ActualCost_SO on _ActualCost_SO.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_PPM_RevisedBudget as _RevisedBudget on _RevisedBudget.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_PPM_TenderCost as _TenderCost on _TenderCost.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_PPM_COM_COST_PO as _COMMITEDCOST_PO on _COMMITEDCOST_PO.WBSElementInternalID = $projection.wbsinternalid
association to Z_I_ProjectBasicData as _Project on _Project.ProjectExternalID = $projection.ProjectExternalID
association to I_WBSElementData_2 as _WBS on _WBS.WBSElementInternalID = $projection.wbsinternalid


{
//    counter,
//    nodeid,
//    nodetype,
//    hierarchylevel,
//    parentcounter,
//    parentnodeid,
    item,
    itemtext,
    ebeln,
//    case when hierarchylevel = 2 or hierarchylevel = 6 then wbsinternalid else '00000000' end as WBSLevel2,
//    case when hierarchylevel = 3 then wbsinternalid else '00000000' end as WBSLevel3,
//    case when hierarchylevel = 4 or hierarchylevel = 5 then wbsinternalid else '00000000' end as WBSLevel4,
    
    case when hierarchylevel = 2 then description else null end as WBSLevel2Descr,
    case when hierarchylevel = 3 then description else null end as WBSLevel3Descr,
    case when hierarchylevel = 4 or hierarchylevel = 6 or hierarchylevel = 7  then description else null end as WBSLevel4Descr,
    
    case when _WBS.WBSElementHierarchyLevel = 2 then wbsinternalid else '00000000' end as WBSLevel2,
    case when _WBS.WBSElementHierarchyLevel = 3 then wbsinternalid else '00000000' end as WBSLevel3,
    case when _WBS.WBSElementHierarchyLevel = 4 then wbsinternalid else '00000000' end as WBSLevel4,
    
    projecttype as ProjectType,
    counter,
    project,
    project as ProjectExternalID,
    _Project.ProjectInternalID,
    hierarchylevel as hierarchyLevel,
    description,
    projectdescription,
    projectobjectnumber,
    wbselement,
    wbsinternalid,
    @Semantics.amount.currencyCode : 'TransactionCurrency'
    orgwtk as POValue,
    wbselementdescription,
    wbselementobjectnumber,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _ActualCost_PO.ActualCostPO,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _ActualCost_SO.ActualCostSO,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _RevisedBudget.RevisedBudget,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _TenderCost.TenderCost,
     @Semantics.amount.currencyCode : 'TransactionCurrency'
    _COMMITEDCOST_PO(p_date:'99991231').CommitedCostPO ,
    //_ActualCost_SO.rwcur as TransactionCurrency,
     case when _Project.ProjectCurrency is initial or _Project.ProjectCurrency is null then cast('AED' as waers) else _Project.ProjectCurrency end as TransactionCurrency
    
    
}
where hierarchylevel <> 1 and hierarchylevel <> 0
