@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for shipment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_SHIP_INV as select from I_DeliveryDocument
{
    
    key  DeliveryDocument,
    cast('' as zchar20 ) as DelType
}
