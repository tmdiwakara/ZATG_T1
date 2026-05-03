@EndUserText.label: 'Jimmy Choo Mandatory Fields'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_MDA_JCMANDTFLD
  as select from ztmda_jimmy_mfld
  association to parent Z_I_MDA_JCMANDTFLD_S as _JimmyChooMandatoAll on $projection.SingletonID = _JimmyChooMandatoAll.SingletonID
{
  key zfld_name as ZfldName,
  zmandatory as Zmandatory,
  zlabel     as Zlabel,
  1 as SingletonID,
  _JimmyChooMandatoAll
  
}
