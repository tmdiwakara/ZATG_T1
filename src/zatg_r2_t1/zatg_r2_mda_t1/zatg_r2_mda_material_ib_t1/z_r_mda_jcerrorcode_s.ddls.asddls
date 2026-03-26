@EndUserText.label: 'Jimmy Choo Error Code Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_R_MDA_JCERRORCODE_S
  as select from I_Language
    left outer join ZTMDA_JIMMY_ECOD on 0 = 0
  composition [0..*] of Z_I_MDA_JCERRORCODE as _JimmyChooErrorCodeT
{
  key 1 as SingletonID,
  _JimmyChooErrorCodeT,
  max( ZTMDA_JIMMY_ECOD.LOCAL_LAST_CHANGED_AT ) as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
