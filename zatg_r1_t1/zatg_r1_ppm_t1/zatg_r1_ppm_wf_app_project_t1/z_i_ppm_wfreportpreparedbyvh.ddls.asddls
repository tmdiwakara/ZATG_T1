@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report Prepared By Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'ProjectQS'
@Search.searchable: true
define view entity Z_I_PPM_WFREPORTPREPAREDBYVH
  as select from Z_R_PPM_WFPROJECTCOSTRPT
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @EndUserText.label: 'Report Prepared By'
  key ProjectQS
}
where
  ProjectQS is not initial
group by
  ProjectQS
