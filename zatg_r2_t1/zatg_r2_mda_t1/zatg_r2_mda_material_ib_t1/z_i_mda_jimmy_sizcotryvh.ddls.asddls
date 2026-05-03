@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Size Country Value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_JIMMY_SIZCOTRYVH
  as select from Z_R_MDA_JIMMY_CHOO
{
      @Search:{defaultSearchElement: true,
                                               fuzzinessThreshold: 0.8,
                                               ranking: #HIGH}
  key SizeCountry
}
group by
  SizeCountry
