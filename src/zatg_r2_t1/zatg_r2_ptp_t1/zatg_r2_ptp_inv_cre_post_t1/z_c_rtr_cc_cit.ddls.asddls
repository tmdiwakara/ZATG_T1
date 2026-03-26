@EndUserText.label: 'Maintain RTR Company Code CIT Groups'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_RTR_CC_CIT
  as projection on Z_I_RTR_CC_CIT
{
  key Bukrs,
  CitGroup,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _RtrCompanyCodeCiAll : redirected to parent Z_C_RTR_CC_CIT_S
  
}
