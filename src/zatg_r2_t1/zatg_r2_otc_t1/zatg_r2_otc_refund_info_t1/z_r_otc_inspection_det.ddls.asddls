@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root entity for mat Inspection Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_INSPECTION_DET
  as select from Z_I_SPE_INSPECRESH

{
  key DelivNumb                           as DeliveryNumber,
  key DelivItem                           as DeliveryItem,
      InspecNo                            as InspectionNumber,
      StgeLoc                             as StorageLocation,
      cast ('' as abap.char(50) )         as InspectionCode,
      cast ('' as abap.char(70) )         as FollowUpCode,
      cast ('' as abap_boolean )          as RefundControl,
      cast ('' as abap.char(3) )          as RefundCode,
      cast ('0.00' as abap.dec( 15, 3 ) ) as CmrQuantity,
      cast ('' as abap_boolean )          as RefundReleased,
      cast ('' as abap.char(10) )         as Supplier,
      cast ('' as abap.char(4) )          as nextPlant,
      cast ('0.00' as abap.dec( 15, 3 ) ) as QtyInspected
}
