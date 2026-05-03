@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MRP Controller VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #C,
        sizeCategory: #L,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'MRPController'
}
@Search.searchable: true
define view entity Z_I_MRPCONTROLLERVH
  as select from I_MRPController
{
      @Search.defaultSearchElement: true
      @Search.ranking: #HIGH
  key Plant,
      @Search:{
        defaultSearchElement: true,
        fuzzinessThreshold: 0.8,
        ranking: #HIGH
      }
      @EndUserText.label: 'MRP Controller'
      @ObjectModel.text.element: ['MRPControllerName']
  key MRPController,
      @EndUserText.label: 'MRP Controller Name'
      MRPControllerName
}
