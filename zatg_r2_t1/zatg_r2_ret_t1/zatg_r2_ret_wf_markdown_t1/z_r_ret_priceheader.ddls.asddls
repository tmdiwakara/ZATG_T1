@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for pick price plan root'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RET_PRICEHEADER
  as select from Z_I_RTR_WRF_PPW_PPDHEAD
  association [0..*] to Z_I_RET_PRICEPLAN_CONSOLIDATE as _association_consoli_im on $projection.PricePlanId = _association_consoli_im.PricePlanId
  association [0..*] to Z_I_RET_PRICEPLAN_BRAND       as _association_brand_im   on $projection.PricePlanId = _association_brand_im.PricePlanId
  association [0..*] to Z_I_RET_PRICEPLAN_SEASON      as _association_season_im  on $projection.PricePlanId = _association_season_im.PricePlanId
  association [0..*] to Z_I_RET_PRICEPLAN_DEPTH       as _association_depth_im   on $projection.PricePlanId = _association_depth_im.PricePlanId

{
  key Ppdnr         as PricePlanId,
      max(PpdArt)   as PricePlanningType,
      Type          as PricePlanType,
      pricePlanText as PricePlanText,
      validFrom     as ValidFrom,
      validTo       as ValidTo,
      createdBy     as CreatedBy,


      _association_consoli_im,
      _association_brand_im,
      _association_season_im,
      _association_depth_im

}
group by
  Ppdnr,
  Type,
  pricePlanText,
  validFrom,
  validTo,
  createdBy
