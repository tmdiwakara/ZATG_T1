@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Order Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #A,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'StatusCode'
}
@Search.searchable: true
define view entity Z_I_OTC_DOCSTPARA_STATUSVH
  as select distinct from Z_I_CA_PARAMETER
{
      @Search:{
              defaultSearchElement: true,
              fuzzinessThreshold: 0.8,
              ranking: #HIGH
            }
  key PropertyVal1                                      as StatusCode,
  key case
      when RicefID = 'OTC-OB-I0007' then 'SFCC'
      when RicefID = 'OTC-OB-I0054'  then 'MAGENTO' end as BoundaryApp,
      PropertyVal2                                      as Description
}
where
  (
       RicefID    = 'OTC-OB-I0007'
    or RicefID    = 'OTC-OB-I0054'
  )
  and  ActionCode = 'VALIDATION'
  and  PropName1  = 'STATUS_CODE'
  and  PropName2  = 'STATUS_DESC'
