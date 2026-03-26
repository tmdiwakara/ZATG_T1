@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Automatic Price Calculation Wrapper'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RET_AUTOPRICINGCAL
  as select from Z_E_I_BDCP2_T2 as BDCP2
    inner join   Z_E_I_A073_T2  as A073 on A073.Knumh = BDCP2.Cdobjid
  //  association [1..1] to a073 as A073 on A073.knumh = BDCP2.Cdchgid
{
  key A073.Matnr,
  key A073.Vkorg,
  key A073.Vtweg,
  key A073.Datab,
  key A073.Datbi,
      A073.Knumh,
      A073.Kschl,
      BDCP2.Cdobjid,
      BDCP2.Cretime
}
where
  BDCP2.Mestype = 'CONDBI';
