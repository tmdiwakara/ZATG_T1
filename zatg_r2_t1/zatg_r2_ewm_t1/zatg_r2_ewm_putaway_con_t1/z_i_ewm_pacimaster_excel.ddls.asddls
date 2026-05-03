@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel view'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_EWM_PACIMASTER_EXCEL
  as select from Z_I_EWM_PACIMASTER
{
      @EndUserText.label: 'Hierarchy Level'
  key ArticleHierarchyLevel,
      @EndUserText.label: 'Hierarchy'
  key ArticleHierarchy,
      @EndUserText.label: 'Plant'
  key Site,
      @EndUserText.label: 'Brand'
  key Brand,
      @EndUserText.label: 'Putaway Control'
      PutawayControl
}
