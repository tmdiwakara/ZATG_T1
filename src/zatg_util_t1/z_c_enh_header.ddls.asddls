@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'enhancement framework root view'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_ENH_HEADER
  provider contract transactional_query
  as projection on Z_R_ENH_HEADER
{
  key EnhID,
      EnhDesc,
      ClassName,
      MethodName,
      EnhSpotName,
      ZExit,
      EnhBadiID,
      BteEvent,
      Active,
      @ObjectModel.text.element: [ 'CreatedByName' ]
      CreatedBy,
      CreatedByName,
      CreatedAt,
      @ObjectModel.text.element: [ 'LastChangedByName' ]
      LastChangedBy,
      LastChangedByName,
      LastChangedAt,

      /* Associations */
      _EnhDetail : redirected to composition child Z_C_ENH_DETAIL
}
