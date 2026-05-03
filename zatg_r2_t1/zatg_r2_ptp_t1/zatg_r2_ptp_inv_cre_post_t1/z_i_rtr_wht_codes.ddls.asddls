@EndUserText.label: 'RTR WHT Codes by Country'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_RTR_WHT_CODES
  as select from ZRTR_ALLOC_WHT
  association to parent Z_I_RTR_WHT_CODES_S as _RtrWhtCodesByCouAll on $projection.SingletonID = _RtrWhtCodesByCouAll.SingletonID
{
  key COUNTRY as Country,
  WHT_CODE as WhtCode,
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
  _RtrWhtCodesByCouAll
  
}
