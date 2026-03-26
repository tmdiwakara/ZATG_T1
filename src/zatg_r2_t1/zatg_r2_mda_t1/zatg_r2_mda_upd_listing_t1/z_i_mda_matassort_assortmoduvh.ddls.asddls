@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Assortment Module Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_matassort_assortmoduVH
  as select from Z_R_MDA_MATERIAL_ASSORTMENT
{
      @Search:{defaultSearchElement: true,
                                    fuzzinessThreshold: 0.8,
                                    ranking: #HIGH}
  key AssortmentModule
}
group by
  AssortmentModule
