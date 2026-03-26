@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for return'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_RETURN
  as select from I_SDDocumentMultiLevelProcFlow

{
  key DocRelationshipUUID,
      SubsequentDocument,
      cast('' as zchar20 ) as InterfaceType
}
