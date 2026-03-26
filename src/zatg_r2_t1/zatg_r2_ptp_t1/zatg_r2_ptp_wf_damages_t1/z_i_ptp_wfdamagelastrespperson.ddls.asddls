@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Last Responsible Person'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_WFDAMAGELASTRESPPERSON
  as select from Z_R_PTP_WFDAMAGEHISTORY
{
  key IncidentID,
      max( WorkflowStepNumber) as WorkflowStepNumber,
      max(RespPerson)          as RespPerson
}
where
  RespPerson is not initial
group by
  IncidentID
