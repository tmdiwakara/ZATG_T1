@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_EWM_PACIMASTER
  provider contract transactional_query
  as projection on Z_R_EWM_PACIMASTER
{
  key ArticleHierarchyLevel,
  key ArticleHierarchy,
  key Site,
  key Brand,
      PutawayControl,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
