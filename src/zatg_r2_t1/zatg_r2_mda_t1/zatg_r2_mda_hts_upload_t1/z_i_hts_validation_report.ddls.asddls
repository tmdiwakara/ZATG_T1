@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HTS validation data REPORT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_HTS_VALIDATION_REPORT as select from Z_I_HTS_VALIDATION
{
    @EndUserText.label: 'HASHKEY'
    @UI.hidden: true
    key HashKey,
    @EndUserText.label: 'L1-HIERARCHY'
    L1Hierarchy,
    @EndUserText.label: 'L1-HIERARCHY_DESC'
    L1HierarchyDesc,
    @EndUserText.label: 'L2-HIERARCHY'
    L2Hierarchy,
     @EndUserText.label: 'L2-HIERARCHY_DESC'
    L2HierarchyDesc,
    @EndUserText.label: 'L3-HIERARCHY'
    L3Hierarchy,
    @EndUserText.label: 'L3-HIERARCHY_DESC'
    L3HierarchyDesc,
    @EndUserText.label: 'L4-HIERARCHY'
    L4Hierarchy,
    @EndUserText.label: 'L4-HIERARCHY_DESC'
    L4HierarchyDesc,
    @EndUserText.label: 'L5-HIERARCHY'
    L5Hierarchy,
    @EndUserText.label: 'L5-HIERARCHY_DESC'
    L5HierarchyDesc,
    @EndUserText.label: 'L6-HIERARCHY'
    L6Hierarchy,
    @EndUserText.label: 'L6-HIERARCHY_DESC'
    L6HierarchyDesc,
    @EndUserText.label: 'L7-HIERARCHY'
    L7Hierarchy,
    @EndUserText.label: 'L7-HIERARCHY_DESC'
    L7HierarchyDesc,
    @EndUserText.label: 'L8-HIERARCHY'
    L8Hierarchy,
    @EndUserText.label: 'L8-HIERARCHY_DESC'
    L8HierarchyDesc,
    @EndUserText.label: 'L9-HIERARCHY'
    L9Hierarchy,
    @EndUserText.label: 'L9-HIERARCHY_DESC'
    L9HierarchyDesc,
    @EndUserText.label: 'AE'
    Ae,
    @EndUserText.label: 'SA'
    Sa,
    @EndUserText.label: 'KW'
    Kw,
    @EndUserText.label: 'QA'
    Qa,
    @EndUserText.label: 'BH'
    Bh,
    @EndUserText.label: 'OM'
    Om,
    @EndUserText.label: 'Description(EN)'
    DescEn,
    @EndUserText.label: 'Description(AR)'
    DescAr, 
    @EndUserText.label: 'Is /SAPSLL/CLSNR Updated'
    IsHtsUpdated
}where HashKey <> ''
