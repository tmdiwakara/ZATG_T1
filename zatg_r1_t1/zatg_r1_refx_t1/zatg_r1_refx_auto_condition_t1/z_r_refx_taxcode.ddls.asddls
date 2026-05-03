@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Condition Type Tax Mapping'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    }
  }
define root view entity Z_R_REFX_TAXCODE
  as select from Z_I_REFX_TAXCODE
  association [1] to Z_I_REFX_CONTRACTTYPETEXT as _ContTypeText on  $projection.ContractType = _ContTypeText.REContractType
  association [1] to I_REConditionTypeText     as _CondTypeText on  $projection.ConditionType = _CondTypeText.REConditionType
                                                                and _CondTypeText.Language    = $session.system_language
{
  key Country,
  key ContractType,
  key ConditionType,
      PostingParamCode,
      _ContTypeText.REContractTypeName  as ContractTypeDesc,
      _CondTypeText.REConditionTypeName as ConditionTypeDesc,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt
}
