@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident History'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_C_PTP_WFDAMAGEHISTORY
  as select from Z_R_PTP_WFDAMAGEHISTORY
{
  key IncidentID,
  key WorkflowStepNumber,
      IncidentTitle,
      @Semantics.user.lastChangedBy: true
      @ObjectModel.text.element: [ 'ActionByName' ]
      ActionBy,
      ActionByName,
      ActionDate,
      ActionTime,
      Resolution,
      RespTeam,
      @ObjectModel.text.element: [ 'RespPersonName' ]
      RespPerson,
      RespPersonName,
      ActionType,
      IncidentDetails,
      FromRole,
      ToRole,
      DecisionNote,
      DelegatedTo,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat
}
