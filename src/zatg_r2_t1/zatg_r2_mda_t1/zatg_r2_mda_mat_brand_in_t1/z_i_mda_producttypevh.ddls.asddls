@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product Type value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity Z_I_MDA_PRODUCTTYPEVH
  as select from Z_R_MDA_MAT_BRAND
{
       @Search:{defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH}
  key  ProductType
}
group by
  ProductType
