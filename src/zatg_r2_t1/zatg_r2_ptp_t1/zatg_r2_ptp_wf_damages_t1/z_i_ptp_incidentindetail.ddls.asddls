@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Incident in Detail'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_INCIDENTINDETAIL
  as select from Z_I_PTP_WFDAMAGEHISTORY   as main
    inner join   Z_I_PTP_INCIDENTINDETAILS as _Details on main.IncidentID = _Details.IncidentID
{
  key main.IncidentID,
  key main.WorkflowStepNumber
}
