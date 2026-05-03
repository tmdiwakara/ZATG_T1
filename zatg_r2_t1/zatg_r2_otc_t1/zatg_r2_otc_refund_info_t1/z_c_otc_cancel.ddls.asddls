@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for return'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_CANCEL provider contract transactional_query  as projection on Z_R_OTC_CANCEL

{
    key SDDocument,   
  
    InterfaceType
    
   
}
