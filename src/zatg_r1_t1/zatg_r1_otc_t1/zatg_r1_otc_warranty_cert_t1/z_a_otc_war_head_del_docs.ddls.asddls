@EndUserText.label: 'Abstract entity for delivery documents'
define abstract entity Z_A_OTC_WAR_HEAD_DEL_DOCS
{
    @Consumption.valueHelpDefinition: [ { entity:{ name: 'I_ProductStdVH', element: 'Product'}, useForValidation: true }]
    key DelDocNo: vbeln;
    //_WarrCert: association to parent Z_A_OTC_WAR_HEAD_CREATE; 
}
