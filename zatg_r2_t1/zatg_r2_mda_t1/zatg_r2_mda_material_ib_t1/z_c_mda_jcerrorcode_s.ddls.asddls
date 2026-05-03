@EndUserText.label: 'Maintain Jimmy Choo Error Code Table Sin'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: [ 'SingletonID' ]
define root view entity Z_C_MDA_JCERRORCODE_S
  provider contract transactional_query
  as projection on Z_R_MDA_JCERRORCODE_S
{
  key SingletonID,
  LastChangedAtMax,
  TransportRequestID,
  HideTransport,
  _JimmyChooErrorCodeT : redirected to composition child Z_C_MDA_JCERRORCODE
  
}
