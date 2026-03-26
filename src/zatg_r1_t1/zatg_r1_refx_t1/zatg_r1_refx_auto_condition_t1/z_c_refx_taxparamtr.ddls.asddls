@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Posting Parameters'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    }
  }
define root view entity Z_C_REFX_TAXPARAMTR
 provider contract transactional_query
 as projection on Z_R_REFX_TAXPARAMTR
{
    key ContractType,
    key PostingParamCode,
    TaxType,
    TaxGroup,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt
}
