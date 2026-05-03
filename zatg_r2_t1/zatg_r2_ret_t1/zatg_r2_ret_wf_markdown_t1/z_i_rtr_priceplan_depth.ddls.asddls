@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for pick price plan data for Depth'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_PRICEPLAN_DEPTH
  as select from Z_I_RTR_WRF_PPW_PPDHEAD
  association to parent Z_R_RTR_PRICEHEADER as _EnhPriceDepth on $projection.PricePlanId = _EnhPriceDepth.PricePlanId
{
  key Ppdnr as PricePlanId,
      ''    as EventId,
      ''    as DepthBrand,
      //''    as OunassMPOwner,
      ''    as LinesOnOffer,
      ''    as StockUnitsofOffer,
      ''    as StockCostofOffer,
      ''    as FullRetailofOfferStock,
      ''    as DiscRetailofOfferStock,
      ''    as AverageDiscount,
      ''    as OfferMargin,
      ''    as MinDiscount,
      ''    as MaxDiscount,
      ''    as NoofLinesatMaxDiscount,
      ''    as PercentofOfferatMaxDis,
      ''    as TotalStockCost,
      ''    as PreOfferRetailStock,
      ''    as PreOfferStockMargin,
      ''    as NewRetailStock,
      ''    as NewStockMargin,

      _EnhPriceDepth
}
