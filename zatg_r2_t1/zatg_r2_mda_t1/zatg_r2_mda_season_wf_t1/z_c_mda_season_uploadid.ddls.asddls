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

define view entity Z_C_MDA_SEASON_UPLOADID
  as select from Z_I_MDA_SEASON_STOCK_SUMMARY
  
  composition [1..*] of  Z_C_MDA_SEASON_STOCK_SUMMARY as _SeasonStockSummary
  
{
  key max(UploadId) as UploadID,
  
  _SeasonStockSummary
}
group by UploadId
