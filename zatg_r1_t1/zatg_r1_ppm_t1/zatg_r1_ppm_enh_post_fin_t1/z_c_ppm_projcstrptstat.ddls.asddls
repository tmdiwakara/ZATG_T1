@EndUserText.label: 'Maintain PPM Project Cost Report Status'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_PPM_PROJCSTRPTSTAT
  as projection on Z_I_PPM_PROJCSTRPTSTAT
{
  key VrStatus,
  Descr,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _PROJCSTRPTSTATALL : redirected to parent Z_C_PPM_PROJCSTRPTSTAT_S
  
}
