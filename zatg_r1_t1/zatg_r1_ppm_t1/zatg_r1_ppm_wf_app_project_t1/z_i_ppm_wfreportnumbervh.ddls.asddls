@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report Number Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'ReportNumber'
@Search.searchable: true
define view entity Z_I_PPM_WFREPORTNUMBERVH
  as select from Z_R_PPM_WFPROJECTCOSTRPT
{
      @EndUserText.label: 'Reporting Month'
  key FormattedMonthYear,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
  key ReportNumber
}
where
      ReportNumber       is not initial
  and FormattedMonthYear is not initial
group by
  ReportNumber,
  FormattedMonthYear
