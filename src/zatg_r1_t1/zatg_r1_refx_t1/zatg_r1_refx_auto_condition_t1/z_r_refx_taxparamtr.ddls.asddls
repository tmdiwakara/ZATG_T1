@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Tax Posting Parameters'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    }
  }
define root view entity Z_R_REFX_TAXPARAMTR
 as select from Z_I_REFX_TAXPARAMTR

{
    key ContractType,
    key PostingParamCode,
    TaxType,
    TaxGroup,
    @Semantics.user.createdBy: true
    CreatedBy,
    @Semantics.systemDateTime.createdAt: true
    CreatedAt,
    @Semantics.user.lastChangedBy: true
    LastChangedBy,
    @Semantics.systemDateTime.lastChangedAt: true
    LastChangedAt
}
