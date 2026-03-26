@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Resolutions VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #B,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'Resolution'
}

@UI.presentationVariant: [{ sortOrder: [{ by: 'Resolution', direction: #ASC }] }]

@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_PTP_DAMAGEWFRESOLUTIONVH
  as select from Z_R_PTP_DAMAGEWFRESOLUTION
{
      @Search: {
          defaultSearchElement: true,
          ranking: #MEDIUM,
          fuzzinessThreshold: 0.8
      }
      @EndUserText.label: 'Resolution'
  key Resolution,
      @EndUserText.label: 'Description'
      @UI.hidden: true
      ResolutionDesc
}
where
  Inactive is initial
