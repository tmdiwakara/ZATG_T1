@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PIR Planning Mode VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #XXL,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'PlaningMode'
}
@Search.searchable: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity Z_I_PTP_PLAN_MODE_VH
  as select from Z_I_CA_PARAMETER as _main
{
      @Search:{
        defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH
      }
      @EndUserText.label: 'Planing Mode'
  key _main.PropName1    as PlaningMode,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @EndUserText.label: 'Description'
      _main.PropertyVal1 as ShortDescription
}
where
      RicefID      = 'PTP-E0010'
  and ActionCode   = 'PLAN_MODE'
  and PropertyVal2 = 'X'
