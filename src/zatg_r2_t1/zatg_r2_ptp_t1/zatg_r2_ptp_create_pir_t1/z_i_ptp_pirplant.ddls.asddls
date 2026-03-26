@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PIR Plant'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_PTP_PIRPLANT
  as select from Z_R_PTP_PIR_FORECAST
{
  key Plant
}
group by
  Plant
