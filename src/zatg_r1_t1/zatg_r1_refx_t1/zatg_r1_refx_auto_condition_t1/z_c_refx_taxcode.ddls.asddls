@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consump. Condition Type Tax Mapping'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    }
  }
define root view entity Z_C_REFX_TAXCODE
  provider contract transactional_query
  as projection on Z_R_REFX_TAXCODE
{
  key Country,
  key ContractType,
  key ConditionType,
      PostingParamCode,
      ContractTypeDesc,
      ConditionTypeDesc,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
