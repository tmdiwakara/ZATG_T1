@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_RTR_PRICEHEADER
  provider contract transactional_query
  as projection on Z_R_RTR_PRICEHEADER

{
  key PricePlanId,
      /* Associations */
      _association_consoli : redirected to composition child Z_C_RTR_PRICEPLAN_CONSOLI,
      _association_brand   : redirected to composition child Z_C_RTR_PRICEPLAN_BRAND,
      
      _association_depth   : redirected to composition child Z_C_RTR_PRICEPLAN_DEPTH,
      _association_season  : redirected to composition child Z_C_RTR_PRICEPLAN_SEASON
}
