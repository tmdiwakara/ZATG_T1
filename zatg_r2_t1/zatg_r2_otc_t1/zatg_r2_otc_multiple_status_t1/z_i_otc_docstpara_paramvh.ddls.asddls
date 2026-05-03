@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Parameter'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #A,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'ParameterName'
}
@Search.searchable: true
define view entity Z_I_OTC_DOCSTPARA_PARAMVH
  as select distinct from Z_I_CA_PARAMETER
{
      @Search:{
              defaultSearchElement: true,
              fuzzinessThreshold: 0.8,
              ranking: #HIGH
            }
  key PropertyVal1 as ParameterName,
      PropertyVal2 as Description
}
where
  (
       RicefID    = 'OTC-OB-I0007'
    or RicefID    = 'OTC-OB-I0054'
  )
  and  ActionCode = 'VALIDATION'
  and  PropName1  = 'PARAM_NAME'
  and  PropName2  = 'PARAM_DESC'
