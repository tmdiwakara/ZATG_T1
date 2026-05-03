@EndUserText.label: 'Maintain MDG CR Mandatory fields'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_MDA_MdgCrMandtFld
  as projection on Z_I_MDA_MdgCrMandtFld
{
  key Model,
  key Crtype,
  key Entity,
  key Field,
  FieldDesc,
  Crstep,
  Createdby,
  Createdat,
  @Consumption.hidden: true
  Lastchangedby,
  @Consumption.hidden: true
  Lastchangedat,
  Locallastchangedat,
  @Consumption.hidden: true
  SingletonID,
  _MdgCrMandatoryFiAll : redirected to parent Z_C_MDA_MdgCrMandtFld_S
  
}
