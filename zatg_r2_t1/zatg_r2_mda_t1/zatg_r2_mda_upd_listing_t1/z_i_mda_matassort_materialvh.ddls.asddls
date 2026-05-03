@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
    }
define view entity Z_I_MDA_matassort_materialVH
  as select from Z_R_MDA_MATERIAL_ASSORTMENT
{
  @Search:{defaultSearchElement: true,
                               fuzzinessThreshold: 0.8,
                               ranking: #HIGH}
  key Material
}
group by
  Material
