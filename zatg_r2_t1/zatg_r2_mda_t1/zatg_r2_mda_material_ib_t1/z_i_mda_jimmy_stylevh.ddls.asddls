@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Style Value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_JIMMY_STYLEVH
  as select from Z_R_MDA_JIMMY_CHOO
{
      @Search:{defaultSearchElement: true,
                                   fuzzinessThreshold: 0.8,
                                   ranking: #HIGH}
  key Style
}
group by
  Style
