@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price consoli'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity Z_C_RTR_PRICEPLAN_CONSOLI
  as projection on Z_I_RTR_PRICEPLAN_CONSOLIDATE
{
  key PricePlanId,
      EventId,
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
      _EnhPriceConsoli : redirected to parent Z_C_RTR_PRICEHEADER
}
