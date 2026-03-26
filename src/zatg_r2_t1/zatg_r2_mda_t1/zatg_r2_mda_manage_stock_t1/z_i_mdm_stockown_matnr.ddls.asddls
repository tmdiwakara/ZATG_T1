@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Mass stock ownership - Material'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDM_STOCKOWN_MATNR
  as select from Z_I_MDM_STOCKOWN
{
  cast('' as abap.char(40) ) as Material,
  cast('' as abap.char(10) ) as ValidFrom
  //    key HierarchyLevel6Code,
  //    key HierarchyLevel6Desc,
  //    HierarchyTopNode,
  //    BrandID,
  //    BrandName,
  //    BrandType,
  //    Location,
  //    VendorNumber,
  //    VendorName,
  //    StockOwnershipType,
  //    ClusterMapping,
  //    FloorMapping,
  //    UserID

}
