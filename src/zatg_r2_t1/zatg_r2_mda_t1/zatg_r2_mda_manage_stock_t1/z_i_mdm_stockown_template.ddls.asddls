@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Template Download'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDM_STOCKOWN_TEMPLATE
  as select from Z_R_MDM_STOCKOWN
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
      FloorMapping,
      //    UserID,
      //    CreatedDate
      '' as ValidFromDate,
      '' as ValidToDate,
      '' as Function

}
