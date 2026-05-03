@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Promotions & Markdown Event Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #B,
        sizeCategory: #S,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Eventtype'
}
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_RTL_EVENTTYPEVH
  as select from Z_I_RET_EVENTTYPE
{
      @Search: {
          defaultSearchElement: true,
          ranking: #MEDIUM,
          fuzzinessThreshold: 0.8
      }
      @ObjectModel.text.element: [ 'Description' ]
      @UI.textArrangement: #TEXT_FIRST
  key EventType as EventType,
      Description,
      @UI.hidden: true
      Application
}
