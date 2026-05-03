@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery items qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DELLINEQTY
  as select from I_DeliveryDocumentItem as item
{
  DeliveryDocument,
  DeliveryQuantityUnit,
  @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
  sum(ActualDeliveryQuantity) as DelQuantity
}
group by
  DeliveryDocument,
  DeliveryQuantityUnit
