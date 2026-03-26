@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Header Details'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PPM_ProjCostHeaderData
  as select distinct from Z_I_PPM_ProjCostHeaderData
  
    composition [0..*] of  Z_C_PPM_ProjCostHeaderItemData as _HeaderItem 
    composition [0..*] of  Z_C_PPM_ProjCostValuationData as _Valuation
    composition [0..*] of  Z_C_PPM_ProjCostDetailData as _CostDetail
    composition [0..*] of  Z_C_PPM_ProjCostItemData as _CostItem
  
{
    key ProjectInternalID,
    ProjectExternalID,
    MainContractNo,
    ContractName,
    ClientName,
    ProjectStatusDescr,
    ProjectStatus,
    ProjectNumber,
    ProjectName,
    ProjectManager,
    ProjectQS,
    ProjectManagerDescr,
    ProjectQSDescr,
    CustomerPurchaseOrderDate,
    RequestedDeliveryDate,
    MainContractTenderValue,
    MainContractCurrentSell,
    TenderMarginOnRevenue,
    TenderMarginCombined_F,
    TurnkeyTenderValue,
    JoineryTenderValue,
    TransactionCurrency,
    cast($session.user_date as abap.dats) as ValuationDate,
    cast($session.user_date as abap.dats) as ReportingMonth,
    cast($session.user_date as abap.dats) as CutOffDate,
    cast('X' as abap.char( 1)) as IsLineItemsRequested,
    
    _HeaderItem,
    _Valuation,
    _CostDetail,
    _CostItem
}
