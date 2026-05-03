@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for return'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_RETURN provider contract transactional_query  as projection on Z_R_OTC_RETURN

{
    key DocRelationshipUUID,
    SubsequentDocument,
    InterfaceType
    
   
}
