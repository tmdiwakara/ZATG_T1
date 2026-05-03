@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Season Stock Summary - Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}

define view entity Z_C_MDA_SEASON_STOCK_SUMMARY
  as select from Z_I_MDA_SEASON_STOCK_SUMMARY
  
  association to parent Z_C_MDA_SEASON_UPLOADID as _Parent on $projection.UploadID = _Parent.UploadID
{
  key UploadId as UploadID,
  key Material,
  key ValuationArea,
  
      Brand,
      CurrentReqSegment,
      CurrentSeason,
      CurrentSeasonYear,
      CurrentCollection,
      CurrentTheme,
      
      NewReqSegment,
      NewSeason,
      NewSeasonYear,
      NewCollection,
      NewTheme,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      SumStock,
      BaseUnit,

      @Semantics.amount.currencyCode: 'Currency'
      SumCost,
      Currency,
      
      _Parent
}
