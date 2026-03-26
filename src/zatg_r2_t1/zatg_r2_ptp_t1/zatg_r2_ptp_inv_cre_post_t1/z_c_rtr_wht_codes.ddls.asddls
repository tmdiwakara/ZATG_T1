@EndUserText.label: 'Maintain RTR WHT Codes by Country'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_RTR_WHT_CODES
  as projection on Z_I_RTR_WHT_CODES
{
  key Country,
  WhtCode,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _RtrWhtCodesByCouAll : redirected to parent Z_C_RTR_WHT_CODES_S
  
}
