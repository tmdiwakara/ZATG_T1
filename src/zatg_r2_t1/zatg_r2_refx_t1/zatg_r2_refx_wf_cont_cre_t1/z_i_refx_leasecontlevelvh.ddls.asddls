@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lease in Contract Level Values'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel: {
    usageType:{
        serviceQuality: #B,
        sizeCategory: #S,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Levels'
}
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_REFX_LEASECONTLEVELVH
  as select from Z_I_CA_PARAMETER
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Approval Level'
  key PropertyVal1 as Levels
}
where
      RicefID    = 'REFX-RE-W0003'
  and ActionCode = 'LEASECONTLEVELVH'
  and PropName1  = 'LEVEL_VALUE'
group by
  PropertyVal1
