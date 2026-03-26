@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for pick price plan data for Consoli'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity Z_I_RET_PRICEPLAN_CONSOLIDATE 
as select from Z_I_RTR_WRF_PPW_PPDHEAD
  association to parent Z_R_RET_PRICEHEADER as _EnhPriceConsoli on $projection.PricePlanId = _EnhPriceConsoli.PricePlanId
{
  key Ppdnr as PricePlanId,
      ''    as EventId,
//      ''    as Brand,
//      ''    as OunassMPOwner,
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

      _EnhPriceConsoli
}
