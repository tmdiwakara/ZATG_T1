@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HTS Validation Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_HTS_VALIDATION as select from zhts_validation
association [0..*] to Z_CA_I_USERVH       as _User         on _User.PersonFullName is not initial
{
    key hash_key as HashKey,
    l1_hierarchy as L1Hierarchy,
    l2_hierarchy as L2Hierarchy,
    l3_hierarchy as L3Hierarchy,
    l4_hierarchy as L4Hierarchy,
    l5_hierarchy as L5Hierarchy,
    l6_hierarchy as L6Hierarchy,
    l7_hierarchy as L7Hierarchy,
    l8_hierarchy as L8Hierarchy,
    l9_hierarchy as L9Hierarchy,
    l1_hierarchy_desc as L1HierarchyDesc,
    l2_hierarchy_desc as L2HierarchyDesc,
    l3_hierarchy_desc as L3HierarchyDesc,
    l4_hierarchy_desc as L4HierarchyDesc,
    l5_hierarchy_desc as L5HierarchyDesc,
    l6_hierarchy_desc as L6HierarchyDesc,
    l7_hierarchy_desc as L7HierarchyDesc,
    l8_hierarchy_desc as L8HierarchyDesc,
    l9_hierarchy_desc as L9HierarchyDesc,
    ae as Ae,
    sa as Sa,
    kw as Kw,
    qa as Qa,
    bh as Bh,
    om as Om,
    desc_en as DescEn,
    desc_ar as DescAr,
    ishtsupdated as IsHtsUpdated,
    createdby as Createdby,
    _User[1:UserID=$projection.Createdby].PersonFullName         as CreatedbyName,
    createdat as Createdat,
    lastchangedby as Lastchangedby,
    _User[1:UserID=$projection.Lastchangedby].PersonFullName     as LastchangedbyName,
    lastchangedat as Lastchangedat
}
