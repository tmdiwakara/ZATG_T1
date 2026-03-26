@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Responsible Person VH'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType: {
        serviceQuality: #D,
        sizeCategory: #M,
        dataClass: #MASTER
    },
    dataCategory: #VALUE_HELP,
    representativeKey: 'ResponsiblePerson'
}
@Search.searchable: true
define view entity Z_I_PTP_DMGRESPONSIBLEPERSNVH
  as select from Z_I_PTP_DAMAGEWFUSER
{
         @EndUserText.label: 'Responsible Person'
         @Search: {
             defaultSearchElement: true,
             ranking: #MEDIUM,
             fuzzinessThreshold: 0.8
         }
         @ObjectModel.text.element: [ 'ResponsiblePersonName' ]
  key    ResponsiblePerson,
         @EndUserText.label: 'Responsible Team'
  key    WFUserRole            as ResponsibleTeam,
         @EndUserText.label: 'Incident Type'
  key    WFType                as IncidentType,
         @EndUserText.label: 'Name'
         @Search: {
             defaultSearchElement: true,
             ranking: #MEDIUM,
             fuzzinessThreshold: 0.8
         }
         ResponsiblePersonName as ResponsiblePersonName,
         @EndUserText.label: 'Notify'
         @UI.hidden: true
         WFUser                as RespPersonEmail
}
