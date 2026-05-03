@EndUserText.label: 'Abstract View for Inv. Snapshot Plant'
define abstract entity Z_A_RET_PHYSINVTORY_WERKS
{
  @EndUserText.label: 'Plant'
  @Consumption.valueHelpDefinition: [{ entity:{ name: 'I_PlantStdVH', element: 'Plant' } }]
  Plant : werks_d;

  root  : association to parent Z_A_RET_PHYSINVTORY;
}
