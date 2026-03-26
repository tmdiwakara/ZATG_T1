@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Priority'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #B,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Priority'
}

@UI.presentationVariant: [{ sortOrder: [{ by: 'IndexNo' }] }]

@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_PTP_DAMAGEWFPRIORITYVH
  as select from Z_I_PTP_DAMAGEWFPRIORITY
{
      @Search: {
          defaultSearchElement: true,
          ranking: #MEDIUM,
          fuzzinessThreshold: 0.8
      }
      @EndUserText.label: 'Priority'
  key Priority,
      @EndUserText.label: 'Description'
      @UI.hidden: true
      Description,

      @UI.hidden: true
      IndexNo
}
