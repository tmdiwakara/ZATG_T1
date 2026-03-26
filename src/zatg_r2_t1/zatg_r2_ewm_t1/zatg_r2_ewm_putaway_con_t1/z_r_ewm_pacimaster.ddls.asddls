@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_EWM_PACIMASTER
  as select from Z_I_EWM_PACIMASTER
{
  key ArticleHierarchyLevel,
  key ArticleHierarchy,
  key Site,
  key Brand,
      PutawayControl,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt
}
