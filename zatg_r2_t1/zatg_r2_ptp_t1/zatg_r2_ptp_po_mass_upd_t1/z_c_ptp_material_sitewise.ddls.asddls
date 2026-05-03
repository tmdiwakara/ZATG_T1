/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_PTP_MATERIAL_SITEWISE  ----------------------------------*
*CDS Description : Material Master Update - Site Wise -------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251116     | DS4K905788        --*
*Description : Site-wise material master update view --------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #CHECK
@AbapCatalog.viewEnhancementCategory: [#NONE]
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #MASTER
}
@EndUserText.label: 'Material Master Update - Site Wise'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity Z_C_PTP_MATERIAL_SITEWISE
  as select from I_Product               as Product
    inner join   I_ProductPlantBasic     as PlantData       on Product.Product = PlantData.Product
    inner join   Z_I_PTP_RoundingProfile as RoundingProfile on  PlantData.Product = RoundingProfile.Product
                                                            and PlantData.Plant   = RoundingProfile.Plant
{
  key Product.Product                 as VariantMaterial,
  key PlantData.Plant                 as Plant,
      PlantData.MRPResponsible        as MRPController,
      PlantData.CountryOfOrigin       as CountryOfOrigin,
      RoundingProfile.RoundingProfile as RoundingProfile
}
