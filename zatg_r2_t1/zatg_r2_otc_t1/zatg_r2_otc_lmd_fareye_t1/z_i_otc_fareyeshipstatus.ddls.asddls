@EndUserText.label: 'FAREYE Shipping status'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #M
@ObjectModel.usageType.dataClass: #MIXED
define view entity Z_I_OTC_FAREYESHIPSTATUS
  as select from zotcshipstatus
  association to parent Z_R_OTC_FAREYESHIPSTATUS_S as _FareyeShippingStAll on $projection.SingletonID = _FareyeShippingStAll.SingletonID
{
  key code as Code,
  status_description as StatusDescription,
  priority as Priority,
  final_update as FinalUpdate,
  active as Active,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt,
  1 as SingletonID,
  _FareyeShippingStAll
  
}
