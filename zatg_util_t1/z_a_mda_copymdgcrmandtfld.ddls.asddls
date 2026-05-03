@EndUserText.label: 'Copy MDG CR Mandatory fields'
define abstract entity Z_A_MDA_CopyMdgCrMandtFld
{
  @EndUserText.label: 'New Data Model'
  Model : ZUSMD_MODEL;
  @EndUserText.label: 'New Type of Chg. Request'
  Crtype : ZUSMD_CREQUEST_TYPE;
  @EndUserText.label: 'New Entity Type'
  Entity : ZUSMD_ENTITY;
  @EndUserText.label: 'New Feldname'
  Field : ZFIELDNAME;
  
}
