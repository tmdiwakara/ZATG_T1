@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Workflow Type VH'
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel:{
    usageType: {
        serviceQuality: #C,
        sizeCategory: #S,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'WFType'
}
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
@UI.presentationVariant: [{ sortOrder: [{ by: 'WFType', direction: #ASC }], visualizations: [{ type: #AS_LINEITEM }] }]
define view entity Z_I_PTP_DAMAGEWFTYPEVH
  as select from Z_R_PTP_DAMAGEWFTYPE
{
      @Search: {
          defaultSearchElement: true,
          ranking: #MEDIUM,
          fuzzinessThreshold: 0.8
      }
      @EndUserText.label: 'Incident Type'
  key WFType,
      @EndUserText.label: 'Description'
      @UI.hidden: true
      WFTypeDesc
}
where
  Inactive is initial
