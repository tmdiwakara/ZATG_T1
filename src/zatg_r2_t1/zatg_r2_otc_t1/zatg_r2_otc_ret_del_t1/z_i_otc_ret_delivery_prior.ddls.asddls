@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Filtering the Deliv.Material Priority'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RET_DELIVERY_PRIOR
  as select from I_DeliveryDocumentItem as _lips
  association [1..1] to Z_I_OTC_PRODUCT_PRIORITY as _prio on _prio.Product = _lips.Material
{
  key _lips.DeliveryDocument,
      min(_prio.Priority)                as min_priority
//      _prio.FashionProdInformationField1 as product_type
}
group by
  _lips.DeliveryDocument
//  _prio.FashionProdInformationField1
