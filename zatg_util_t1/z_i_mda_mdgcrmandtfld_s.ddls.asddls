@EndUserText.label: 'MDG CR Mandatory fields Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_MDA_MdgCrMandtFld_S
  as select from    I_Language
    left outer join ztmda_cr_mfld on 0 = 0
  composition [0..*] of Z_I_MDA_MdgCrMandtFld as _MdgCrMandatoryField
{
  key 1                                          as SingletonID,
      _MdgCrMandatoryField,
      max( ztmda_cr_mfld.locallastchangedat )    as LastChangedAtMax,
      cast( '' as sxco_transport)                as TransportRequestID,
      cast( 'X' as abap_boolean preserving type) as HideTransport

}
where
  I_Language.Language = $session.system_language
