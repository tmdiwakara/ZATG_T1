@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view Manage stock ownership'
define root view entity Z_R_MDM_STOCKOWN
  as select from Z_I_MDM_STOCKOWN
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
//  key ltrim(VendorNumber, '0') as VendorNumber,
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
      RowIdentifier,
      UserID,
      CreatedDate,
      ValidFrom,
      ValidTo,
      '' as function,
      ChangedDate,
      ChangedUser
}
