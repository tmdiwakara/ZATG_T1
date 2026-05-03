@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help CN type posting parameter'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'ContractType'
}
@Search.searchable: true
define view entity Z_I_REFX_RECNPOSTPARAMVH
  as select from Z_I_REFX_TAXPARAMTR
  association [1] to Z_I_REFX_CONTRACTTYPETEXT as _ContTypeText on  $projection.ContractType = _ContTypeText.REContractType 
{
      @Search:{
      defaultSearchElement: true,
      fuzzinessThreshold: 0.8,
      ranking: #HIGH
      }
  key ContractType,
  _ContTypeText.REContractTypeName as ContractTypeDesc
}
group by
  ContractType,
  _ContTypeText.REContractTypeName
  
