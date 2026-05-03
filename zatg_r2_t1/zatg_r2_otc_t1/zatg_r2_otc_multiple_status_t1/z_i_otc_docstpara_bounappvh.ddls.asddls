@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Boundary Application'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #A,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'BoundaryApplication'
}
@Search.searchable: true
define view entity Z_I_OTC_DOCSTPARA_BOUNAPPVH
  as select distinct from Z_I_CA_PARAMETER
{
      @Search:{
              defaultSearchElement: true,
              fuzzinessThreshold: 0.8,
              ranking: #HIGH
            }
  key PropertyVal1 as BoundaryApplication
}
where
  (
       RicefID    = 'OTC-OB-I0007'
    or RicefID    = 'OTC-OB-I0054'
  )
  and  ActionCode = 'VALIDATION'
  and  PropName1  = 'BOUNDARY_APP'
