@EndUserText.label: 'Maintain ATG   Mapping Table V2'
@AccessControl.authorizationCheck: #NOT_ALLOWED
@Metadata.allowExtensions: true
define view entity Z_C_CA_MAPPING
  as projection on Z_I_CA_MAPPING
{
  key Boundaryapp,
  key Businessobject,
  key PropSeqNo,
      Boundaryappkey1,
      Boundaryappvalue1,
      Sapkey1,
      Sapvalue1,
      Boundaryappkey2,
      Boundaryappvalue2,
      Sapkey2,
      Sapvalue2,
      Boundaryappkey3,
      Boundaryappvalue3,
      Sapkey3,
      Sapvalue3,
      Boundaryappkey4,
      Boundaryappvalue4,
      Sapkey4,
      Sapvalue4,
      Boundaryappkey5,
      Boundaryappvalue5,
      Sapkey5,
      Sapvalue5,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,
      @Consumption.hidden: true
      SingletonID,
      _MappingS : redirected to parent Z_C_CA_MAPPING_S

}
