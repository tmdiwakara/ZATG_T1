@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price season'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity Z_C_RTR_PRICEPLAN_SEASON
  as projection on Z_I_RTR_PRICEPLAN_SEASON
{
  key PricePlanId,
      EventId,
      Season,
      Phase,
      LinesOnOffer,
      StockUnitsofOffer,
      StockCostofOffer,
      FullRetailofOfferStock,
      DiscRetailofOfferStock,
      AverageDiscount,
      OfferMargin,
      MinDiscount,
      MaxDiscount,
      NoofLinesatMaxDiscount,
      PercentofOfferatMaxDis,
      TotalStockCost,
      PreOfferRetailStock,
      PreOfferStockMargin,
      NewRetailStock,
      NewStockMargin,
      /* Associations */
      _PriceSeason : redirected to parent Z_C_RTR_PRICEHEADER
}
