@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Allocation Original'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ppm_alloc_origin
  as select from zrtr_all_origin as AllocOrigin
{
  key AllocOrigin.bukrs                 as CompanyCode,
  key AllocOrigin.cycle                 as Cycle,
      AllocOrigin.created_by            as CreatedBy,
      AllocOrigin.created_at            as CreatedAt,
      AllocOrigin.last_changed_by       as LastChangedBy,
      AllocOrigin.last_changed_at       as LastChangedAt,
      AllocOrigin.local_last_changed_at as LocalLastChangedAt
}
