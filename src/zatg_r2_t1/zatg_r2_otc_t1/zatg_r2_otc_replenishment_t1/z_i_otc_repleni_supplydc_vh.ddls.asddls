@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for supplying DC'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENI_SUPPLYDC_VH
  as select from I_Plant
{
      @Search:{defaultSearchElement: true,
                                                       fuzzinessThreshold: 0.8,
                                                       ranking: #HIGH}
  key Plant as SupplyingDC,
      PlantName as SupplyingName
}
where
  PlantCategory = 'B'
group by
  Plant,
  PlantName;
