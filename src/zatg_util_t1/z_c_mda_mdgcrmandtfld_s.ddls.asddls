@EndUserText.label: 'Maintain MDG CR Mandatory fields Singlet'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_MDA_MdgCrMandtFld_S
  provider contract transactional_query
  as projection on Z_I_MDA_MdgCrMandtFld_S
{
  key SingletonID,
      LastChangedAtMax,
      TransportRequestID,
      HideTransport,
      _MdgCrMandatoryField : redirected to composition child Z_C_MDA_MdgCrMandtFld

}
