@EndUserText.label: 'Maintain FAREYE Shipping status'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #M
@ObjectModel.usageType.dataClass: #MIXED
define view entity Z_C_OTC_FAREYESHIPSTATUS
  as projection on Z_I_OTC_FAREYESHIPSTATUS
{
  key Code,
  StatusDescription,
  Priority,
  FinalUpdate,
  Active,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _FareyeShippingStAll : redirected to parent Z_C_OTC_FAREYESHIPSTATUS_S
  
}
