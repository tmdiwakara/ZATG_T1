@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product Standard ID Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity Z_I_MDA_PRODUCTSTANDARDIDVH
  as select from Z_R_MDA_MAT_BRAND
{
      @Search:{defaultSearchElement: true,
      fuzzinessThreshold: 0.8,
      ranking: #HIGH}

  key ProductStandardID
}
group by
  ProductStandardID
