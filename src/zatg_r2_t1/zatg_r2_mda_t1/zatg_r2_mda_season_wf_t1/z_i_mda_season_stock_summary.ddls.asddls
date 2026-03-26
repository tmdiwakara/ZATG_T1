@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Season Stock Summary - Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}

define view entity Z_I_MDA_SEASON_STOCK_SUMMARY
  as select from Z_I_MDA_SEASON_STOCK_DETAIL
{
   UploadId,
   Matnr as Material,
   BrandName as Brand,
   ValuationArea,
   
   ReqSegmentOld as CurrentReqSegment,
   FshSeasonOld as CurrentSeason,
   FshSeasonYearOld as CurrentSeasonYear,
   FshCollectionOld as CurrentCollection,
   FshThemeOld as CurrentTheme,
   
   ReqSegment as NewReqSegment,
   FshSeason as NewSeason,
   FshSeasonYear as NewSeasonYear,
   FshCollection as NewCollection,
   FshTheme as NewTheme,

  
  @Semantics.quantity.unitOfMeasure: 'BaseUnit'
  //sum( StockQuantity ) as SumStock,
  StockQuantity as SumStock,
  BaseUnit,
  
  @Semantics.amount.currencyCode: 'Currency'  
//  sum( StockValue ) as SumCost,
  StockValueAED  as SumCost,
  Site,
  DisplayCurrency as Currency
}
//group by
//  UploadId,
//  Matnr,
//  BrandName,
//  FshSeasonOld,
//  FshCollectionOld, 
//  FshSeason,
//  FshCollection,
//  BaseUnit,
//  Currency,
//  Site
//  
