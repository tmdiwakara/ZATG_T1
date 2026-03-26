@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for material hirerachy ID'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENI_HIREID_VH
  as select from Z_I_OTC_REPLENISHMENT_HIRID_VH
{
      @Search:{defaultSearchElement: true,
                                                fuzzinessThreshold: 0.8,
                                                ranking: #HIGH}
  key HierId,
      Ltext,
      HierIdText
}
group by
  HierId,
  Ltext,
  HierIdText
