@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for return'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_CANCEL as select from  Z_I_SDBusinessData

{
    
    key SDDocument,   
    
    cast('' as zchar20 ) as InterfaceType
    
}
group by SDDocument
