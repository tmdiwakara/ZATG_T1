@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
@EndUserText.label: 'Season Stock Detail - Base View'
@Metadata.ignorePropagatedAnnotations: true

define view entity Z_I_MDA_SEASON_STOCK_DETAIL
  as select from Z_I_MDA_Material_Valuation
{
  key Matnr,
  key Brand,
  key UploadId,
      ValuationArea,
      BrandName, 
      ReqSegmentOld,
      FshSeasonOld,
      FshSeasonYearOld,
      FshCollectionOld,
      FshThemeOld,
      ReqSegment,
      FshSeason,
      FshSeasonYear,
      FshCollection,
      FshTheme,
      FshSegment,
      Department,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      StockQuantity,
      BaseUnit,
      @Semantics.amount.currencyCode: 'Currency'
      StockValue,
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      case
        when Currency = 'AED'
          then StockValue
        else currency_conversion(
               amount => StockValue,
               source_currency => Currency,
               target_currency => cast('AED' as abap.cuky),
               exchange_rate_date => $session.system_date,
               exchange_rate_type => 'M'
             )
      end as StockValueAED,
      Site,
      Currency,
      cast('AED' as abap.cuky) as DisplayCurrency
}
