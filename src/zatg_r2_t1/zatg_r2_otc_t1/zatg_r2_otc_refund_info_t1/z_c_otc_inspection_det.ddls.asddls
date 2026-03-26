@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Mat Inspection Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_INSPECTION_DET
  provider contract transactional_query
  as projection on Z_R_OTC_INSPECTION_DET
{
  key DeliveryNumber,
  key DeliveryItem,
      InspectionNumber,
      StorageLocation,
      InspectionCode,
      FollowUpCode,
      RefundControl,
      RefundCode,
      CmrQuantity,
      RefundReleased,
      Supplier,
      nextPlant,
      QtyInspected
}
