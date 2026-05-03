@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Status Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity Z_I_MDA_STATUSVH
  as select from ztmda_mat_brand
{
      @Search:{defaultSearchElement: true,
            fuzzinessThreshold: 0.8,
            ranking: #HIGH}
  key zstatus as Zstatus
}
group by
  zstatus
