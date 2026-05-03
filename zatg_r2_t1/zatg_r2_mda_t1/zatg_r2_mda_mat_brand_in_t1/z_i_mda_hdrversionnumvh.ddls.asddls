@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Header Version Number Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}@Search.searchable: true
define view entity Z_I_MDA_HDRVERSIONNUMVH
  as select from Z_R_MDA_MAT_BRAND
{
       @Search:{defaultSearchElement: true,
       fuzzinessThreshold: 0.8,
       ranking: #HIGH}
  key  HeaderVersionNumber
}
group by
  HeaderVersionNumber
