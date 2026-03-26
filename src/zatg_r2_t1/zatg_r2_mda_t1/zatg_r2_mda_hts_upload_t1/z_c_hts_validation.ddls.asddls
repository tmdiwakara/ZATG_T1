@EndUserText.label: 'HTS Validation Data'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.dataClass: #MIXED
define root view entity Z_C_HTS_VALIDATION
  provider contract transactional_query as projection on Z_R_HTS_VALIDATION
{
   key HashKey,
   L1Hierarchy,
   L2Hierarchy,
   L3Hierarchy,
   L4Hierarchy,
   L5Hierarchy,
   L6Hierarchy,
   L7Hierarchy,
   L8Hierarchy,
   L9Hierarchy,
   L1HierarchyDesc,
   L2HierarchyDesc,
   L3HierarchyDesc,
   L4HierarchyDesc,
   L5HierarchyDesc,
   L6HierarchyDesc,
   L7HierarchyDesc,
   L8HierarchyDesc,
   L9HierarchyDesc,
   Ae,
   Sa,
   Kw,
   Qa,
   Bh,
   Om,
   DescEn,
   DescAr,
   IsHtsUpdated,
   @ObjectModel.text.element: [ 'CreatedbyName' ]
   Createdby,
   CreatedbyName,
   Createdat,
   @ObjectModel.text.element: [ 'LastchangedbyName' ]
   Lastchangedby,
   LastchangedbyName,
   Lastchangedat
}
