@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project Number Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'Project'
@Search.searchable: true
define view entity Z_I_PPM_WFPROJECTNUMBERVH
  as select from Z_R_PPM_WFPROJECTCOSTRPT
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @EndUserText.label: 'Project'
  key Project,
      @EndUserText.label: 'Project Description'
      max(ProjectDescription) as ProjectDescription
}
where
      Project            is not initial
group by
  Project
