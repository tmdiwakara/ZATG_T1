@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Logs damage decisions and resolution.'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L
define root view entity Z_R_PTP_WFDAMAGEHISTORY
  as select from Z_I_PTP_WFDAMAGEHISTORY
  association [0..*] to Z_I_USERVH as _User on _User.PersonFullName is not initial
{
  key IncidentID,
  key WorkflowStepNumber,
      IncidentTitle,
      ActionBy,
      _User[1: UserID=$projection.actionby ].PersonFullName as ActionByName,
      @Semantics.systemDateTime.createdAt: true
      ActionDate,
      @Semantics.systemDateTime.createdAt: true
      ActionTime,
      Resolution,
      RespTeam,
      RespPerson,
      _User[1:UserID=$projection.respperson].PersonFullName as RespPersonName,
      ActionType,
      IncidentDetails,
      FromRole,
      ToRole,
      DecisionNote,
      DelegatedTo,
      @Semantics.user.createdBy: true
      Createdby,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat
}
