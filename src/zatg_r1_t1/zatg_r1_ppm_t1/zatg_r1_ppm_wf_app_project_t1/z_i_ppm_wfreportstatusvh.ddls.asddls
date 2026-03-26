@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report Status Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'ReportStatus'
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_PPM_WFREPORTSTATUSVH
  as select from Z_R_PPM_WFPROJECTCOSTRPT
{
      @UI.hidden: true
  key ReportStatus,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
      @EndUserText.label: 'Report Status'
      max(ReportStatusDesc) as ReportStatusDesc

}
where
  ReportStatusDesc is not initial
group by
  ReportStatus
