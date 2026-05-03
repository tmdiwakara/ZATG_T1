@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR: Country Withholding Tax Configuration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ppm_country_wht_config
  as select from zrtr_alloc_wht
{
  key country,
      alloc_account as Account,
      witht         as WithholdingTaxType,
      wht_code      as WithholdingTaxCode

}
