@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for SFCC return and cancel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_RETURN_CANCEL_SFCC
  as select from I_SDDocumentMultiLevelProcFlow
{

  key DocRelationshipUUID,
      SubsequentDocument,
      cast('' as zchar20 ) as InterfaceType
}
