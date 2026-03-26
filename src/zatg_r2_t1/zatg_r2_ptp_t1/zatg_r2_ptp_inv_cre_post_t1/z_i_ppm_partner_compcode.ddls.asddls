@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Partner Company Code Mapping'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_ppm_partner_compcode
  as select from zrtr_hoca_partcc as PartnerComp
{
  key PartnerComp.zuonr                 as Assignment,
      PartnerComp.bukrs                 as PartnerCompanyCode,
      PartnerComp.created_by            as CreatedBy,
      PartnerComp.created_at            as CreatedAt,
      PartnerComp.last_changed_by       as LastChangedBy,
      PartnerComp.last_changed_at       as LastChangedAt,
      PartnerComp.local_last_changed_at as LocalLastChangedAt
}
