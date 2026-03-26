@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for pick price plan data for Brand'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity Z_I_RET_PRICEPLAN_BRAND
  as select from Z_I_RTR_WRF_PPW_PPDHEAD
{
  key Ppdnr as PricePlanId,
      ''    as EventId,
      ''    as Brand,
      ''    as OunassMPOwner,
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
      ''    as NewStockMargin
}
