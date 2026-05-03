@EndUserText.label: 'Maintain PTP Studio Sites Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_PTP_StudioSite_S
  provider contract transactional_query
  as projection on Z_I_PTP_StudioSite_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _PtpStudioSites : redirected to composition child Z_C_PTP_StudioSite
  
}
