@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for purchasing group'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENI_EKORG_VH
  as select from Z_I_OTC_REPLENI_EORD
{
      @Search:{defaultSearchElement: true,
                                                                   fuzzinessThreshold: 0.8,
                                                                   ranking: #HIGH}
  key Ekorg
}
group by
  Ekorg;
