@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price depth'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity Z_C_RTR_PRICEPLAN_DEPTH 
as projection on Z_I_RTR_PRICEPLAN_DEPTH
{
    key PricePlanId,
    EventId,
    DepthBrand,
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
    _EnhPriceDepth : redirected to parent Z_C_RTR_PRICEHEADER
}
