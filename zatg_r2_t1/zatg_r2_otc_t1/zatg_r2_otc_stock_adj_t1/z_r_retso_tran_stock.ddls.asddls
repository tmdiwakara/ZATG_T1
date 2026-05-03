@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Transfering Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #XL,
    dataClass: #MIXED    
}
define root view entity Z_R_RETSO_TRAN_STOCK as select from Z_I_Material_Doc
{
   key MaterialDocument
}


