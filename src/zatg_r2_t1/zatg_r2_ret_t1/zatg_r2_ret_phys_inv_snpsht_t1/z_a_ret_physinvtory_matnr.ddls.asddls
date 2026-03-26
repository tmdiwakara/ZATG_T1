@EndUserText.label: 'Abstract View for Inv. Snapshot Material'
define abstract entity Z_A_RET_PHYSINVTORY_MATNR
{
  @Consumption.valueHelpDefinition: [ { entity:{ name: 'I_ProductStdVH', element: 'Product'}, useForValidation: true }]
  Material : matnr;

  root     : association to parent Z_A_RET_PHYSINVTORY;
}
//Materails
//materail
