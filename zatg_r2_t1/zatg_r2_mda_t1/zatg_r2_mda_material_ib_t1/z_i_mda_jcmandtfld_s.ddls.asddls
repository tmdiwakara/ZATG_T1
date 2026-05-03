@EndUserText.label: 'Jimmy Choo Mandatory Fields Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_MDA_JCMANDTFLD_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_MDA_JCMANDTFLD'
  composition [0..*] of Z_I_MDA_JCMANDTFLD as _JimmyChooMandatoryF
{
  key 1 as SingletonID,
  _JimmyChooMandatoryF,
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
