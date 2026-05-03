@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lease in Contract Position Values'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel: {
    usageType:{
        serviceQuality: #B,
        sizeCategory: #S,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Postion'
}
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
@Metadata.allowExtensions: true
define view entity Z_I_REFX_LEASECONTPOSITIONVH
  as select from Z_I_CA_PARAMETER
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key PropertyVal1 as Postion,
      PropSeq
}
where
      RicefID    = 'REFX-RE-W0003'
  and ActionCode = 'LEASECONTPOSITIONVH'
  and PropName1  = 'POSITION_VALUE'
