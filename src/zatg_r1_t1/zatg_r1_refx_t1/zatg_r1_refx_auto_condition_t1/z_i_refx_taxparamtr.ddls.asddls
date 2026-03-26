@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax Posting Parameters for Contracts'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_REFX_TAXPARAMTR as select from zrefx_taxparamtr
{
    key recntype    as ContractType,
    key termno      as PostingParamCode,
    taxtype         as TaxType,
    taxgroup        as TaxGroup,
    created_by      as CreatedBy,
    created_at      as CreatedAt,
    last_changed_by as LastChangedBy,
    last_changed_at as LastChangedAt  
}
