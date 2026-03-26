@EndUserText.label: 'Maintain MDG Change Request Attachment H'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_MDA_MDGCrAttach_S
  provider contract transactional_query
  as projection on Z_R_MDA_MDGCrAttach_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _MdgChangeRequestAtt : redirected to composition child Z_C_MDA_MDGCrAttach
  
}
