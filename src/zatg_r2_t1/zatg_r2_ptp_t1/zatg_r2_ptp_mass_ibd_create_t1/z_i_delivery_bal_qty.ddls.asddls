@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view to calculate the balance qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_DELIVERY_BAL_QTY
  as select from I_DeliveryDocumentItem
{
//  key DeliveryDocument,
//  key DeliveryDocumentItem,
      ReferenceSDDocument,
      right(ReferenceSDDocumentItem, 5) as ReferenceSDDocumentItem, 
//      cast(ReferenceSDDocumentItem as abap.numc(5)) as ReferenceSDDocumentItem,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum(ActualDeliveryQuantity) as ActualDeliveryQuantity,
      DeliveryQuantityUnit
}
group by
//  DeliveryDocument,
//  DeliveryDocumentItem,
  ReferenceSDDocument,
  ReferenceSDDocumentItem,
  DeliveryQuantityUnit
