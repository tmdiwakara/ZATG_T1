@EndUserText.label: 'Maintain MDG Change Request Attachment H'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_MDA_MDGCrAttach
  as projection on Z_I_MDA_MDGCrAttach
{
  key Model,
  key BoundaryApp,
  key DmsDoctyp,
  key Counter,
  BoundaryLbl,
  Mandatory,
  NamingKey,
  Entity,
  Prefix,
  @Consumption.hidden: true
  SingletonID,
  _MdgChangeRequestAll : redirected to parent Z_C_MDA_MDGCrAttach_S
  
}
