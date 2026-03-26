@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for pick price plan root'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RTR_PRICEHEADER 
as select from Z_I_RTR_WRF_PPW_PPDHEAD
  composition [0..*] of Z_I_RTR_PRICEPLAN_CONSOLIDATE as _association_consoli
  composition [0..*] of Z_I_RTR_PRICEPLAN_BRAND       as _association_brand
  composition [0..*] of Z_I_RTR_PRICEPLAN_DEPTH       as _association_depth
  composition [0..*] of Z_I_RTR_PRICEPLAN_SEASON      as _association_season
{
  key Ppdnr as PricePlanId,

      _association_consoli,
      _association_brand,
      _association_depth,
      _association_season
}

