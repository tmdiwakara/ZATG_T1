@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for get EORD Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENI_EORD
  as select from Z_I_OTC_REPLENISHMENT_EORD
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
