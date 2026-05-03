@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for hirerachy node 6'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENI_HIRENODE6_VH
  as select from Z_I_OTC_REPLENI_EORD
{
      @Search:{defaultSearchElement: true,
                                                                                     fuzzinessThreshold: 0.8,
                                                                                     ranking: #HIGH}
  key HierNode6
}
group by
  HierNode6;
