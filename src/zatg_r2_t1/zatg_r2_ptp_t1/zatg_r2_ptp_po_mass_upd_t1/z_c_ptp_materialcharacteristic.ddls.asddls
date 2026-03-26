@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #MASTER
}
@EndUserText.label: 'Material Characteristic'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: false
define view entity Z_C_PTP_MaterialCharacteristic
  as select from  Z_I_PTP_RETL_CHAR_VALUES as CharacteristicValues

  
{
   key  cast ( CharacteristicInternalID as atinn_no_conv preserving type ) as CharacteristicInternalID,
   key RetailCharacteristicValue,
   key Language,
   RetailCharacteristicValueDesc

}
