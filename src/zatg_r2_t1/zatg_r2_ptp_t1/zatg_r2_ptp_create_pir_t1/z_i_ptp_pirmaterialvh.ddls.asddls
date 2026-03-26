@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PIR Material VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #XXL,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Product'
}
@Search.searchable: true
define view entity Z_I_PTP_PIRMATERIALVH

  as select from I_Product            as _main
    inner join   Z_I_PTP_MATERIAL_DES as _Prdtext on _Prdtext.Material = _main.Product
  association [0..1] to Z_I_PTP_MATERIAL_DES as _Material on _Material.Material = _main.Product
{
      @ObjectModel.text.association: '_Material'
      @Search: {
        defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH
      }
  key _main.Product,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'External Product ID'
      _main.ProductExternalID,

      _Prdtext.MaterialName,
      _Material // association projected

}


//  as select from Z_I_PTP_PIRMATERIAL as main
//    inner join   I_Product           as _Product on main.product = _Product.Product
//{
//      @ObjectModel.text.association: '_Text'
//      @Search:{
//        defaultSearchElement: true,
//        fuzzinessThreshold: 0.8,
//        ranking: #HIGH
//      }
//  key _Product.Product,
//      @Search.defaultSearchElement: true
//      @Search.fuzzinessThreshold: 0.8
//      @Search.ranking: #HIGH
//      @EndUserText.label: 'External Product ID'
//      _Product.ProductExternalID,
//
//      _Product._Text
//}
