@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item Product VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #XL,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Product'
}
@Search.searchable: true
define view entity Z_I_PRODUCTDMGVH
  as select from I_Product
{
      @ObjectModel.text.association: '_Text'
      @Search:{
        defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH
      }
  key Product,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'External Product ID'
      ProductExternalID,

      _Text,

      @UI.hidden: true
      @ObjectModel.text.element: [ 'BrandName' ]
      Brand,
      @UI.hidden: true
      _BrandText[1:Language=$session.system_language].BrandName,
      @UI.hidden: true
      SizeOrDimensionText

}
