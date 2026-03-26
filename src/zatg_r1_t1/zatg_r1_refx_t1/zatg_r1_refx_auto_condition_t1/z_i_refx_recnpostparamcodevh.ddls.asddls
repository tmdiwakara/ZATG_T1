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
    representativeKey: 'PostingParamCode'
}
@Search.searchable: true
define view entity Z_I_REFX_RECNPOSTPARAMCODEVH
  as select from Z_I_REFX_TAXPARAMTR
{
      @Search:{
      defaultSearchElement: true,
      fuzzinessThreshold: 0.8,
      ranking: #HIGH
      }
  key ContractType,
  key PostingParamCode
}
group by
  ContractType,
  PostingParamCode
