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
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_PTP_DMGRESPONSIBLEPERSN_VL
  as select from Z_I_PTP_DAMAGEWFUSER
{
          @EndUserText.label: 'Responsible Person'
          @Search: {
              defaultSearchElement: true,
              ranking: #MEDIUM,
              fuzzinessThreshold: 0.8
          }
          @ObjectModel.text.element: [ 'ResponsiblePersonName' ]
  key     ResponsiblePerson          as ResponsiblePerson,
          @EndUserText.label: 'Name'
          @Search: {
              defaultSearchElement: true,
              ranking: #MEDIUM,
              fuzzinessThreshold: 0.8
          }
          max(ResponsiblePersonName) as ResponsiblePersonName
}
group by
  ResponsiblePerson
