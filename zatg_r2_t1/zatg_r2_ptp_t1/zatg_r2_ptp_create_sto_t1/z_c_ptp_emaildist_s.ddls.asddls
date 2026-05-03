@EndUserText.label: 'Maintain PTP Email Distribution List Sin'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_PTP_EMAILDIST_S
  provider contract transactional_query
  as projection on Z_I_PTP_EMAILDIST_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _PtpEmailDistributio : redirected to composition child Z_C_PTP_EMAILDIST
  
}
