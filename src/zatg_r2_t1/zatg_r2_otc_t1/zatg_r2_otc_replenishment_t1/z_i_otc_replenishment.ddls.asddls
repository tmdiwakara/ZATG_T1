@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for replenishment data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_I_OTC_REPLENISHMENT
  as select from I_Language
{
  key Language,
      LanguageISOCode
}
