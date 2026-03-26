@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS Consumption view for replenishment data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_OTC_REPLENISHMENT
  provider contract transactional_query
  as projection on Z_R_OTC_REPLENISHMENT
{
  key Language,
      LanguageISOCode
}
