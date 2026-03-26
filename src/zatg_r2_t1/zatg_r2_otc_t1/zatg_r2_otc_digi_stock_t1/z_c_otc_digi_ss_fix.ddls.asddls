@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection  view for fixed % value maintain'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_OTC_DIGI_SS_FIX
  provider contract transactional_query
  as projection on Z_R_OTC_DIGI_SS_FIX
{
  key Region,
  key DigiPlatform,
      Ounass,
      Blm,
      Mono,
      SplitCount
}
