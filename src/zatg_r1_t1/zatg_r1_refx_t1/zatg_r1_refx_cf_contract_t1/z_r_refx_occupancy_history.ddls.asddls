@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View of Occupancy_History'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_REFX_Occupancy_History
  as select from Z_I_REFX_Occupancy_History
{
  key Rooccguid,
      ObjectID,
      cast('' as char4)                  as SFRecordID,
      IsVacant,
      VacancyReason,
      ValidFrom,
      //      ValidTo,
      cast($session.system_date as dats) as ValidTo
}
