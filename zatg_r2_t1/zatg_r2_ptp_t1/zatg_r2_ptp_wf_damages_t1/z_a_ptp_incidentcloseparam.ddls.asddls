@EndUserText.label: 'Damage Incident Close Params'
define root abstract entity Z_A_PTP_INCIDENTCLOSEPARAM
{
  @Consumption.valueHelpDefinition: [{ entity:{ name: 'Z_I_PTP_DAMAGEWFRESOLUTIONVH', element: 'Resolution' }, useForValidation: true}]
  resolution  : zresolution;
  @EndUserText.label: 'Remarks'
  @UI.multiLineText: true
  inc_details : zde_inc_details;
}
