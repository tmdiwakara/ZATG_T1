@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS Consumption view for replenishment EOD data'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity Z_C_OTC_REPLENI_EORD
  provider contract transactional_query
  as projection on Z_R_OTC_REPLENI_EORD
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
