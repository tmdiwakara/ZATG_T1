@EndUserText.label: 'RTR Markup Percentages'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_RTR_MARKUP_PER
  as select from ZRTR_MU_PER
  association to parent Z_I_RTR_MARKUP_PER_S as _RtrMarkupPercentAll on $projection.SingletonID = _RtrMarkupPercentAll.SingletonID
{
  key FROM_DATE as FromDate,
  key TO_DATE as ToDate,
  key FROM_REGION as FromRegion,
  key TO_REGION as ToRegion,
  MARKUP_PER as MarkupPer,
  @Semantics.user.createdBy: true
  CREATED_BY as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  CREATED_AT as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  LAST_CHANGED_BY as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  LAST_CHANGED_AT as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  LOCAL_LAST_CHANGED_AT as LocalLastChangedAt,
  1 as SingletonID,
  _RtrMarkupPercentAll
  
}
