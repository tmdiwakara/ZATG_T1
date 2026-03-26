@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Header Item Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjCostHeaderItemData
  as select from    Z_I_ProjectBasicData     as Project
    inner join      I_WBSElementData_2       as WBSElement       on Project.ProjectInternalID = WBSElement.ProjectInternalID
    left outer join Z_I_PPM_CumulativeToDate as CumulativeToDate on CumulativeToDate.WBSElement = WBSElement.WBSElementInternalID

{
  Project.ProjectInternalID,
  Project.ProjectExternalID,
  Project.ProjectDescription,
  WBSElement.WBSElementInternalID,
  WBSElement.WBSElement,
  WBSElement.WBSElementExternalID,
  WBSElement.WBSDescription,
  Project.ProjectCurrency,
  WBSElement.ProjectType,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  //CumulativeToDate.CumulativeToDate,
  case when CumulativeToDate.CumulativeToDate < 0 then -1 * CumulativeToDate.CumulativeToDate else CumulativeToDate.CumulativeToDate end as CumulativeToDate,

  case when Project.ProjectCurrency is initial or Project.ProjectCurrency is null
  then
   case when CumulativeToDate.TransactionCurrency is initial or CumulativeToDate.TransactionCurrency is null
    then cast('AED' as waers)
    else   CumulativeToDate.TransactionCurrency end 
  else
    Project.ProjectCurrency end                                                                                                         as TransactionCurrency

}
where
     WBSElement.WBSElementHierarchyLevel = 1
  or WBSElement.WBSElementHierarchyLevel = 2
