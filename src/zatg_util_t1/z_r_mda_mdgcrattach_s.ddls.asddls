@EndUserText.label: 'MDG Change Request Attachment Handling S'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_R_MDA_MDGCrAttach_S
  as select from I_Language
    left outer join I_CstmBizConfignLastChgd on I_CstmBizConfignLastChgd.ViewEntityName = 'Z_I_MDA_MDGCRATTACH'
  composition [0..*] of Z_I_MDA_MDGCrAttach as _MdgChangeRequestAtt
{
  key 1 as SingletonID,
  _MdgChangeRequestAtt,
  I_CstmBizConfignLastChgd.LastChangedDateTime as LastChangedAtMax,
  cast( '' as SXCO_TRANSPORT) as TransportRequestID,
  cast( 'X' as ABAP_BOOLEAN preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
