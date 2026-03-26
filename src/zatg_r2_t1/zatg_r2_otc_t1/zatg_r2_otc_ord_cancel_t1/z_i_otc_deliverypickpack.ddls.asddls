@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Del level Pick/Pack status for FullCanc'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DeliveryPickPack
  as select from Z_I_EWM_DeliveryStatus
{
  key DeliveryUUID,
  key DeliveryStatusType,
      max(Status) as Status,
      max(EWMDeliveryStatus) as EWMDeliveryStatus
} 
where
      DeliveryStatusType = 'DPI'
  and EWMDeliveryStatus  = '9'
group by DeliveryUUID, DeliveryStatusType
