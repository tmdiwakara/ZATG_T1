@AbapCatalog.sqlViewName: 'ZI_CHARACNAMES'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #C,
  sizeCategory: #S,
  dataClass: #MASTER
}
@EndUserText.label: 'Characteristics Names'
@Metadata.ignorePropagatedAnnotations: true
define view Z_I_PTP_CharacteristicsNames
  as select from Z_I_CA_PARAMETER
  
  association to I_ClfnCharacteristic as _ATGColorCharacteristic on $projection.ATGColorName = _ATGColorCharacteristic.Characteristic
  association to I_ClfnCharacteristic as _ATGSizeCharacteristic on $projection.ATGSizeName = _ATGSizeCharacteristic.Characteristic
  
{
  // do not use - start
  PropName1,
  PropertyVal1 as SupplierColorName,
  PropName2,
  PropertyVal2 as SupplierSizeName,
  PropName3,
  PropertyVal3 as ATGColorName,
  PropName4,
  PropertyVal4 as ATGSizeName,
  // do not use - end
  
  PropertyVal1 as ColorName,
  PropertyVal2 as SizeName,
  
  _ATGColorCharacteristic.CharcInternalID as ATGColorCharacteristicID,
  _ATGSizeCharacteristic.CharcInternalID  as ATGSizeCharacteristicID  

}

where
      RicefID    = 'PTP-E0002'
  and ActionCode = 'MATERIAL_CHARAC_NAMES'
  and PropSeq    = '0001'
