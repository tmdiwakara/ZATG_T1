@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS Root view for replenishment EOD data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_REPLENI_EORD
  as select from Z_I_OTC_REPLENI_EORD
{
  key Matnr,
  key Werks,
  key Zeord,
      Vdatu,
      Bdatu,
      Lifnr,
      Ekorg,
      Brand,
      BrandDescription,
      HierNode2,
      HierNode6
}
