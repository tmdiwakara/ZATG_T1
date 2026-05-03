@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS Root View for transfer Product'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #XL,
    dataClass: #MIXED    
}

define root view entity Z_R_RETSO_TRAN_PRODUCT
  as select from Z_I_PO_HEADER
{
  key PurchasingDocument
}
