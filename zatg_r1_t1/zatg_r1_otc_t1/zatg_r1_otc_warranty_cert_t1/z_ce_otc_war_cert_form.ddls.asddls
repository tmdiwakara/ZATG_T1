@EndUserText.label: 'Form Input'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_OTC_WAR_CERT_INPUT'
@ObjectModel.semanticKey: [ 'DeliveryDocument' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}
define root custom entity Z_CE_OTC_WAR_CERT_FORM 
{
     @Consumption.valueHelpDefinition: 
  [{  label: 'Brand Name', entity: {   name: 'Z_I_OTC_Wcert_DelDocVH' ,  element: 'DelNo'  } ,useForValidation: true    }] 
  @Consumption.filter.multipleSelections: true
    key DeliveryDocument    : vbeln;
    Version :zwversion;
}
