@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for get genaric product'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_GENARIC_PROCDUCT
  as select from I_Product
{
  key cast( Product as abap.char(18) )           as Product,
      cast( ProductExternalID as abap.char(18) ) as ProductExternalID,
      CrossPlantConfigurableProduct              as CrossPlantConfigurableProduct
}
