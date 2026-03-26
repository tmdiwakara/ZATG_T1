@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view of Occupancy History'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_REFX_Occupancy_History
  provider contract transactional_query
  as projection on Z_R_REFX_Occupancy_History
{
  key Rooccguid,
      ObjectID,
      SFRecordID,
      IsVacant,
      VacancyReason,
      ValidFrom,
      ValidTo
}
