@EndUserText.label: 'abstract entity for site input param'
define abstract entity z_a_OTC_site_param

{
@Consumption.valueHelpDefinition: [{ 
    entity: { name: 'I_PlantStdVH', element: 'Plant' } }]
  Site : abap.char(4);
  
//  @EndUserText.label: 'Site Description'
////  @UI.: false  // Make it read-only
//  SiteDescription : abap.char(40);
  
  @EndUserText.label: 'Activate'
  Activate : abap_boolean; // Checkbox: true (active), false (inactive)
  
}
