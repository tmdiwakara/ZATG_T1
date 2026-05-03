@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Logs damage decisions and resolution.'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_WFDAMAGEHISTORY
  as select from zptp_wf_dmg_hist
{
  key incident_id   as IncidentID,
  key item_no       as WorkflowStepNumber,
      inc_title     as IncidentTitle,
      resolution    as Resolution,
      respteam      as RespTeam,
      respperson    as RespPerson,
      inc_details   as IncidentDetails,
      action_by     as ActionBy,
      action_date   as ActionDate,
      action_time   as ActionTime,
      action_type   as ActionType,
      from_role     as FromRole,
      to_role       as ToRole,
      decision_note as DecisionNote,
      delegated_to  as DelegatedTo,
      createdby     as Createdby,
      createdat     as Createdat,
      lastchangedby as Lastchangedby,
      lastchangedat as Lastchangedat
}
