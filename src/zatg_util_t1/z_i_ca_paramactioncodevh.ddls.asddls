@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Action Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #A,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP
}
@Search.searchable: true
define view entity Z_I_CA_PARAMACTIONCODEVH
  as select from Z_I_CA_PARAMETER
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #MEDIUM
  key RicefID,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key ActionCode
}
group by
  RicefID,
  ActionCode
