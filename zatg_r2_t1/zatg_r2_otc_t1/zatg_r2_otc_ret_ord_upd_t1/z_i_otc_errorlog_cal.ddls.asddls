@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Error Log Summary'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ERRORLOG_CAL
  as select from Z_I_OTC_ERRORLOG
{
  key file_id,
      count( distinct UniqueKey) as LogCount
}
group by
  file_id
