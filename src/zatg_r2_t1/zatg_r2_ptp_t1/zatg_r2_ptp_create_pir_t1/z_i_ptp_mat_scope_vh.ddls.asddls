@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PIR Material Scope VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #XXL,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'MaterialScope'
}
@Search.searchable: true
define view entity Z_I_PTP_MAT_SCOPE_VH
  as select from Z_I_CA_PARAMETER as _main
{
      @Search:{
        defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH
      }
  @EndUserText.label: 'Material Scope'    
  key _main.PropName1    as MaterialScope,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Description'
      _main.PropertyVal1 as Description
}
where
      RicefID      = 'PTP-E0010'
  and ActionCode   = 'MAT_SCOPE'
  and PropertyVal2 = 'X'
