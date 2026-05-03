@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PIR Materials'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_PTP_PIRMATERIAL
  as select from Z_R_PTP_PIR_FORECAST as main
{
  key Product
}
group by
  Product
