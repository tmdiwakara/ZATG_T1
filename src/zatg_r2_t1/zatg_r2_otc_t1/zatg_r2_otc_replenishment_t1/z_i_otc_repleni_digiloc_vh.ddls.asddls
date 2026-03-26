@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for digital trading location'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENI_DIGILOC_VH
  as select from I_Plant
{
      @Search:{defaultSearchElement: true,
                                                                         fuzzinessThreshold: 0.8,
                                                                         ranking: #HIGH}
  key Plant     as Plant,
      PlantName as Description
}
where
      PlantCategory       = 'A'
  and DistributionChannel = '20'
group by
  Plant,
  PlantName
