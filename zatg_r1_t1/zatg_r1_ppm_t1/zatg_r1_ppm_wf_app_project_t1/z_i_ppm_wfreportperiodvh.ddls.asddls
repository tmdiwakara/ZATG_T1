@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report Period Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'YearMonth'
@Search.searchable: true
@Metadata.allowExtensions: true
define view entity Z_I_PPM_WFREPORTPERIODVH
  as select from Z_R_PPM_WFPROJECTCOSTRPT
{
          @UI.hidden: true
  key     YearMonth,
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.8
          @Search.ranking: #MEDIUM
          @EndUserText.label: 'Report Month'
          FormattedMonthYear
}
where
  FormattedMonthYear is not initial
group by
  FormattedMonthYear,
  YearMonth
