@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view Manage stock ownership'
@Metadata.allowExtensions: true
define root view entity Z_C_MDM_STOCKOWN
  provider contract transactional_query
  as projection on Z_R_MDM_STOCKOWN

{
      //  key HierarchyLevel6Code,
      //  key HierarchyLevel6Desc,
      //  key HierarchyTopNode,
      //      BrandID,
      //      BrandName,
      //      BrandType,
      //      Location,
      //      VendorNumber,
      //      VendorName,
      //      StockOwnershipType,
      //      ClusterMapping,
      //      FloorMapping,
      //      UserID,
      //      CreatedDate

  key HierarchyLevel6Code,
  key HierarchyTopNode,
  key BrandID,
  key VendorNumber,
  key StockOwnershipType,
  key BrandType,
  key Location,
      HierarchyLevel6Desc,

      BrandName,
      //BrandType,

      //Location,

      VendorName,

      ClusterMapping,
      FloorMapping,
      UserID,
      CreatedDate,
      ValidFrom,
      ValidTo
}
