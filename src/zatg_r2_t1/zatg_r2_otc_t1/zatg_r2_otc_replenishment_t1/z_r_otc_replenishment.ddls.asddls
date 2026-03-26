@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS Root view for replenishment data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_REPLENISHMENT
  as select from Z_I_OTC_REPLENISHMENT
{
  key Language,
      LanguageISOCode
}
