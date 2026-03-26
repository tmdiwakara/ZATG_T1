@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Complex Promotion Total Stock'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_RET_MARKDOWN_CP_STOCKCOST
  as select from Z_I_RET_PRODUCTVALUATION    as _stock
    inner join   Z_I_RET_PROMOTION_DIMENSION as _material on _stock.F_Product = _material.Material
    inner join   Z_I_RET_OFFERLOCATION       as _location on  _stock.ValuationArea = _location.Location
                                                          and _material.EventID    = _location.EventID
                                                          and _material.VersionID  = _location.VersionID
{
  key _material.EventID,
  key _material.VersionID,
      //_stock.Currency,
      cast('' as waers)              as Currency,
      @Semantics.amount.currencyCode: 'Currency'
      sum(_stock.TotalValStockValue) as SumTotalValStockValue
}
group by
  _material.EventID,
  _material.VersionID
//_stock.Currency
