@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Responsible Team VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #D,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'ResponsibleTeam'
}
@Search.searchable: true
define view entity Z_I_PTP_DMGRESPONSIBLETEAMVH
  as select from Z_I_PTP_DAMAGEWFUSER
{
      @EndUserText.label: 'Responsible Team'
      @Search: {
          defaultSearchElement: true,
          ranking: #MEDIUM,
          fuzzinessThreshold: 0.8
      }
  key WFUserRole as ResponsibleTeam,
      @UI.hidden: true
  key WFType     as IncidentType
}
group by
  WFType,
  WFUserRole
