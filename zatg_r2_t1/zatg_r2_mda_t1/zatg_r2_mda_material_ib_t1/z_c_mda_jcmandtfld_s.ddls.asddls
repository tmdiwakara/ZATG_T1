@EndUserText.label: 'Maintain Jimmy Choo Mandatory Fields Sin'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_MDA_JCMANDTFLD_S
  provider contract transactional_query
  as projection on Z_I_MDA_JCMANDTFLD_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _JimmyChooMandatoryF : redirected to composition child Z_C_MDA_JCMANDTFLD
  
}
