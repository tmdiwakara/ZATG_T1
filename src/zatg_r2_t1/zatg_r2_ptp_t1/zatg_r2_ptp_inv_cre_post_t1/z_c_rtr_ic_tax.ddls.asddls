@EndUserText.label: 'Maintain RTR Inter Company Tax Codes'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_RTR_IC_TAX
  as projection on Z_I_RTR_IC_TAX
{
  key FromBukrs,
  key ToBukrs,
  InputTax,
  OutputTax,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _RtrInterCompanyTAll : redirected to parent Z_C_RTR_IC_TAX_S
  
}
