@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Complex Promotion Summary'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_MARKDOWN_COMPLEX_PROMO
  as select from Z_I_RET_MARKDOWNEVNTHDR
  association [0..1] to Z_I_RET_MARKDOWN_CP_LIO        as _LIO        on  $projection.EventID   = _LIO.EventID
                                                                      and $projection.VersionID = _LIO.VersionID
  association [0..1] to Z_I_RET_MARKDOWN_CP_TOTALSTOCK as _TotalStock on  $projection.EventID   = _TotalStock.EventID
                                                                      and $projection.VersionID = _TotalStock.VersionID
  association [0..1] to Z_I_RET_MARKDOWN_CP_STOCKCOST  as _StockCost  on  $projection.EventID   = _StockCost.EventID
                                                                      and $projection.VersionID = _StockCost.VersionID
{
  key EventID,
  key VersionID,
      _LIO.LinesonOffer,
      _TotalStock.BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      _TotalStock.SumTotalValStockQuantity as StockUnitsofOffer,
      _StockCost.Currency,
      @Semantics.amount.currencyCode: 'Currency'
      _StockCost.SumTotalValStockValue     as StockCostofOffer,
      Description                          as PromoMechanics,
      StartDate                            as PromoStartDate,
      EndDate                              as PromoEndDate
}
where
  EventType = 'CP'
