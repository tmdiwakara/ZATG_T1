@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for shipment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_SHIP_INV provider contract transactional_query  as projection on Z_R_SHIP_INV

{
    key DeliveryDocument,
    DelType
   
}
