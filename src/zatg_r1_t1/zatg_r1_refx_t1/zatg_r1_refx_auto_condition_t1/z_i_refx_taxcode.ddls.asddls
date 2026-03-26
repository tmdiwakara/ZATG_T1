@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Condition Type Tax Mapping'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_REFX_TAXCODE
  as select from zrefx_taxcode
{
  key land1           as Country,
  key recntype        as ContractType,
  key condtype        as ConditionType,
      termno          as PostingParamCode,
      //recntxt         as ContractTypeDesc,
      //xcondtypem      as ConditionTypeDesc,
      created_by      as CreatedBy,
      created_at      as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
