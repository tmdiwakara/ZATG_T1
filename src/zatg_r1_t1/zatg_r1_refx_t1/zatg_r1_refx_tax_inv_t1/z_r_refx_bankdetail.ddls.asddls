@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZREFX_BANKDETAIL'
define root view entity Z_R_REFX_BANKDETAIL
  as select from zrefx_bankdetail as BuildingBankDetails
{
  key company_code as CompanyCode,
  key building_no as BuildingNo,
  iban_no as IbanNo,
  arabic_addr as ArabicAddr,
  english_addr as EnglishAddr,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_date as CreatedDate,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  local_last_changed_at as LocalLastChangedAt
  
}
