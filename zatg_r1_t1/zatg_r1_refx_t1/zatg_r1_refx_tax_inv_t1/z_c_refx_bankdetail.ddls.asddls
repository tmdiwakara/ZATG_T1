@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_REFX_BANKDETAIL'
@ObjectModel.semanticKey: [ 'CompanyCode' ]
define root view entity Z_C_REFX_BANKDETAIL
provider contract transactional_query
  as projection on Z_R_REFX_BANKDETAIL
{
  key CompanyCode,
   key BuildingNo,
  IbanNo,
  ArabicAddr,
  EnglishAddr,
  LastChangedAt
  
}
