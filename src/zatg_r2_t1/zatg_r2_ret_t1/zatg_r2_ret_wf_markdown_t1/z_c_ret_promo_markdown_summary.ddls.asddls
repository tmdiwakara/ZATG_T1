@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Promotions & Markdown Summary Report'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_RET_PROMO_MARKDOWN_SUMMARY
  provider contract transactional_query
  as projection on Z_R_RET_PROMO_MARKDOWN_SUMMARY
{
  key  EventID,
  key  RowIndex,
       VersionID,
       PricePlan,
       @ObjectModel.text.element: [ 'EventTypeDescription' ]
       EventType,
       EventTypeDescription,
       @ObjectModel.text.element: [ 'CreatedByName' ]
       CreatedBy,
       CreatedByName,

       IsComplexPromo,
       isVisibleBrand,
       isVisibleConsolidate,
       isVisibleDepth,
       isVisibleSeason,

       //Complex Promotion
       LinesonOffer,
       @Semantics.quantity.unitOfMeasure: 'BaseUnit'
       StockUnitsofOffer,
       @Semantics.amount.currencyCode: 'Currency'
       StockCostofOffer,
       PromoMechanics,
       PromoStartDate,
       PromoEndDate,
       BaseUnit,
       Currency,

       _Header,
       _Sites
}
