@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for price brand'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity Z_C_RTR_PRICEPLAN_BRAND 
as projection on Z_I_RTR_PRICEPLAN_BRAND
{
    key PricePlanId,
    EventId,
    Brand,
    OunassMPOwner,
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
    _EnhPriceBrand : redirected to parent Z_C_RTR_PRICEHEADER
}
