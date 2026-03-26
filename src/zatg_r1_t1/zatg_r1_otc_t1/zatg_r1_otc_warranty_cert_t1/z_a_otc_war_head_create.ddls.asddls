@EndUserText.label: 'Warranty Certificate Create'
define root abstract entity Z_A_OTC_WAR_HEAD_CREATE
{

  @EndUserText.label: 'Warranty Certificate No'
  key WCertNo       : abap.char(16);
  key DeliveryList: abap.string;
  Version : abap.char(3);
//  @EndUserText.label: 'Delivery Documents'
//    @Consumption.valueHelpDefinition: [ { entity:{ name: 'I_ProductStdVH', element: 'Product'}, useForValidation: true }]
//  _Deliveries : composition [1..*] of Z_A_OTC_WAR_HEAD_DEL_DOCS ;
   
}
