@EndUserText.label: 'Maintain Jimmy Choo Mandatory Fields'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_MDA_JCMANDTFLD
  as projection on Z_I_MDA_JCMANDTFLD
{
  key ZfldName,
  Zmandatory,
  @Consumption.hidden: true
  SingletonID,
  _JimmyChooMandatoAll : redirected to parent Z_C_MDA_JCMANDTFLD_S
  
}
