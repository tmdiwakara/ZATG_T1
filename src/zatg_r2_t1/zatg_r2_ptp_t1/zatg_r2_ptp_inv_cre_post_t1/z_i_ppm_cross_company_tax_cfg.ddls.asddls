@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RTR: Inter-Company Tax Code Configuration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ppm_cross_company_tax_cfg
  as select from zrtr_ic_tax
{
  key from_bukrs as FromCompanyCode,
  key to_bukrs as ToCompanyCode,
      input_tax as InputTaxCode,
      output_tax as OutputTaxCode,
      created_by as CreatedBy,
      created_at as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt
}
