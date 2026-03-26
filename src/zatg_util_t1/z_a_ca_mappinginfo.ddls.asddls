@EndUserText.label: 'Mapping Info Event Payload'
define abstract entity Z_A_CA_MAPPINGINFO
{
  FromSystem : zchar10;
  ToSystem   : zboundary_app;
  FromAgency : zboundary_app_value;
  ToAgency   : zsap_app_value;
  event_type : char1;
}
