@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Lease in Contract Function Values'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel: {
    usageType:{
        serviceQuality: #B,
        sizeCategory: #S,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Function'
}
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity Z_I_REFX_LEASECONTFUNCVH
  as select from Z_I_CA_PARAMETER
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Function'
  key PropertyVal1 as Function
}
where
      RicefID    = 'REFX-RE-W0003'
  and ActionCode = 'LEASECONTAPPRMATRX'
  and PropName1  = 'FUNCTION_VALUE'
