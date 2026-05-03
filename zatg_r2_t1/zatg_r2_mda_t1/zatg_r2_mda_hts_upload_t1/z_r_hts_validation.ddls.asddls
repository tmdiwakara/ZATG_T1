@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HTS Validation Data'
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.dataClass: #MIXED
define root view entity Z_R_HTS_VALIDATION as select from Z_I_HTS_VALIDATION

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
    @Semantics.user.createdBy: true
    Createdby,
    CreatedbyName,
    @Semantics.systemDateTime.createdAt: true
    Createdat,
    @Semantics.user.lastChangedBy: true
    Lastchangedby,
    LastchangedbyName,
    @Semantics.systemDateTime.lastChangedAt: true
    Lastchangedat
}
