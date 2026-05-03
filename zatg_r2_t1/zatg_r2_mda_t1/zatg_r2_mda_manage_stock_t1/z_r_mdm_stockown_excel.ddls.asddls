@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS root for import excel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_MDM_STOCKOWN_EXCEL
  as select from Z_I_MDM_STOCKOWN
{
      //    key HierarchyLevel6Code,
    key HierarchyLevel6Desc,
      //    HierarchyTopNode,
      //    BrandID,
      BrandName,
      //    BrandType,
      //    Location,
      //    VendorNumber,
      VendorName,
      Location,
      StockOwnershipType,
      ClusterMapping,
      FloorMapping
      //    UserID,
      //    CreatedDate
}
