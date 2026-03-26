@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View on Product & Priority table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_PRODUCT_PRIORITY
  as select from I_Product            as _product
    inner join   Z_I_OTC_PROD_PRIORTY as _prio on _product.FashionProdInformationField1 = _prio.ProductType

{
  key _product.Product,
      _product.FashionProdInformationField1,
      _prio.Priority
}
