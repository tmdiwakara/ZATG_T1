@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery process code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DELIVERYPROCESSCODE
  as select from Z_I_EWM_DELIVERYPROCESSCODE
{
  key DeliveryUUID,
  key EWMDeliveryProcessCode,
      max(DeliveryDocumentCategory) as DeliveryDocumentCategory
}
where
  EWMDeliveryProcessCode = 'O001'
group by DeliveryUUID, EWMDeliveryProcessCode
