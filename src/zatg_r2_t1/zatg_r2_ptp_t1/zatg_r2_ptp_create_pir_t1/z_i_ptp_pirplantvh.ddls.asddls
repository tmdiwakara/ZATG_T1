@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Plant VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #XXL,
        dataClass: #MIXED
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Plant'
}
@Search.searchable: true
define view entity Z_I_PTP_PIRPLANTVH
  as select from I_Plant as _main
{
      @ObjectModel.text.element: ['PlantName']
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key _main.Plant,
      @Semantics.text: true
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      _main.PlantName
}



//  as select from Z_I_PTP_PIRPLANT as _main
//    inner join   I_Plant          as _Plant on _main.Plant = _Plant.Plant
//{
//      @ObjectModel.text.element: ['PlantName']
//      @Search.defaultSearchElement: true
//      @Search.fuzzinessThreshold: 0.8
//      @Search.ranking: #HIGH
//  key _Plant.Plant,
//      @Semantics.text: true
//      @Search.defaultSearchElement: true
//      @Search.fuzzinessThreshold: 0.8
//      @Search.ranking: #HIGH
//      _Plant.PlantName
//}
