@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HTS validation data template'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_HTS_VALIDATION_TEMPLATE as select from Z_I_HTS_TEMPLATE_DATAV1 as md9
{
    
    @EndUserText.label: 'HASHKEY'
    key cast('' as abap.char(32)) as HashKey,
    @EndUserText.label: 'L1-HIERARCHY'
    md9.L1Hierarchy,
    @EndUserText.label: 'L1-HIERARCHY_DESC'
    md9.L1HierarchyDesc,
    @EndUserText.label: 'L2-HIERARCHY'
    md9.L2Hierarchy,
     @EndUserText.label: 'L2-HIERARCHY_DESC'
    md9.L2HierarchyDesc,
    @EndUserText.label: 'L3-HIERARCHY'
    md9.L3Hierarchy,
    @EndUserText.label: 'L3-HIERARCHY_DESC'
    md9.L3HierarchyDesc,
    @EndUserText.label: 'L4-HIERARCHY'
    md9.L4Hierarchy,
    @EndUserText.label: 'L4-HIERARCHY_DESC'
    md9.L4HierarchyDesc,
    @EndUserText.label: 'L5-HIERARCHY'
    md9.L5Hierarchy,
    @EndUserText.label: 'L5-HIERARCHY_DESC'
    md9.L5HierarchyDesc,
    @EndUserText.label: 'L6-HIERARCHY'
    md9.L6Hierarchy,
    @EndUserText.label: 'L6-HIERARCHY_DESC'
    md9.L6HierarchyDesc,
    @EndUserText.label: 'L7-HIERARCHY'
    md9.L7Hierarchy,
    @EndUserText.label: 'L7-HIERARCHY_DESC'
    md9.L7HierarchyDesc,
    @EndUserText.label: 'L8-HIERARCHY'
    md9.L8Hierarchy,
    @EndUserText.label: 'L8-HIERARCHY_DESC'
    md9.L8HierarchyDesc,
    @EndUserText.label: 'L9-HIERARCHY'
    md9.L9Hierarchy,
    @EndUserText.label: 'L9-HIERARCHY_DESC'
    md9.L9HierarchyDesc,
    @EndUserText.label: 'AE'
    cast('' as abap.char(30)) as Ae,
    @EndUserText.label: 'SA'
    cast('' as abap.char(30)) as Sa,
    @EndUserText.label: 'KW'
    cast('' as abap.char(30)) as Kw,
    @EndUserText.label: 'QA'
    cast('' as abap.char(30)) as Qa,
    @EndUserText.label: 'BH'
    cast('' as abap.char(30)) as Bh,
    @EndUserText.label: 'OM'
    cast('' as abap.char(30)) as Om,
    @EndUserText.label: 'Description(EN)'
    cast('' as abap.char(1333)) as DescEn,
    @EndUserText.label: 'Description(AR)'
    cast('' as abap.char(1333)) as DescAr
}
