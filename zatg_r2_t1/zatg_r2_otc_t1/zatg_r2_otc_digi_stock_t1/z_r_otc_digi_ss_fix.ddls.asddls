@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for fixed % value maintainenace'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_DIGI_SS_FIX
  as select from zotc_digi_ss_fix
{
  key region        as Region,
  key digi_platform as DigiPlatform,
      ounass        as Ounass,
      blm           as Blm,
      mono          as Mono,
      split_count   as SplitCount
}
