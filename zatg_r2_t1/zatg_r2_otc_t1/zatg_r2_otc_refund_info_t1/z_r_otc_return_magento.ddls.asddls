@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for magento return'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_RETURN_MAGENTO
  as select from I_SDDocumentMultiLevelProcFlow

{
  key DocRelationshipUUID
}
