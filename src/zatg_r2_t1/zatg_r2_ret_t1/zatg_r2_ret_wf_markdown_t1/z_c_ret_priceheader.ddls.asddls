@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_RET_PRICEHEADER
  provider contract transactional_query
  as projection on Z_R_RET_PRICEHEADER

{
  key PricePlanId,
      PricePlanningType,
      PricePlanType,
      PricePlanText,
      ValidFrom,
      ValidTo,
      CreatedBy,


      /* Associations */
      _association_consoli_im,
      _association_brand_im,
      _association_season_im,
      _association_depth_im


}
