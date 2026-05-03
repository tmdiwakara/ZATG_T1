@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_EWM_PACIMASTER
  as select from zewmpacimaster
{
  key article_hierarchy_level as ArticleHierarchyLevel,
  key article_hierarchy       as ArticleHierarchy,
  key site                    as Site,
  key brand                   as Brand,
      putaway_control         as PutawayControl,
      created_by              as CreatedBy,
      created_at              as CreatedAt,
      last_changed_by         as LastChangedBy,
      last_changed_at         as LastChangedAt
}
