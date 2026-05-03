@EndUserText.label: 'Abstract Entity for Occupancy History'
define abstract entity Z_A_REFX_OCCUPANCY_HISTORY
{
  ObjectID   : recaobjnr;
  SFRecordID : abap.char( 4 );
  //  IsVacant      : rebdisvacant;
  //  VacancyReason : rebdvacreason;
  ValidFrom  : dats;
  ValidTo    : dats;
}
