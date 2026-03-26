@EndUserText.label: 'RTR Inter Company Tax Codes'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_RTR_IC_TAX
  as select from ZRTR_IC_TAX
  association to parent Z_I_RTR_IC_TAX_S as _RtrInterCompanyTAll on $projection.SingletonID = _RtrInterCompanyTAll.SingletonID
{
  key FROM_BUKRS as FromBukrs,
  key TO_BUKRS as ToBukrs,
  INPUT_TAX as InputTax,
  OUTPUT_TAX as OutputTax,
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
  _RtrInterCompanyTAll
  
}
