@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'EWM Statuses'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_EcomOrdEWMStatus
  as select from    I_SalesDocumentItem            as SalesItem
    left outer join I_DeliveryDocumentItem         as DeliveryItem   on  SalesItem.SalesDocument     = DeliveryItem.ReferenceSDDocument
                                                                     and SalesItem.SalesDocumentItem = DeliveryItem.ReferenceSDDocumentItem
    left outer join I_DeliveryDocument             as Delivery       on DeliveryItem.DeliveryDocument = Delivery.DeliveryDocument
    left outer join Z_I_EWM_OutboundDeliveryStatus as Item           on Delivery.DeliveryDocument = Item.OutboundDelivery
    left outer join Z_I_EWM_DeliveryStatus         as deliverystatus on deliverystatus.DeliveryUUID = Item.OutboundDeliveryOrderUUID
{
  SalesItem.SalesDocument,
  SalesItem.SalesDocumentItem,
  Delivery.DeliveryDocument,
  deliverystatus.DeliveryCategory

} //where DeliveryStatusType = 'DPI'
