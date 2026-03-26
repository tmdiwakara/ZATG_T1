@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for ZR_CA_SYNC_INFO'
@ObjectModel.semanticKey: [ 'Wricef', 'Object', 'EventType' ]
define root view entity Z_C_CA_SYNC_INFO
  provider contract transactional_query
  as projection on ZR_CA_SYNC_INFO
{
  key Wricef,
  key Object,
  key EventType,
  LastSyncDate,
  LastSyncTime,
  SubType,
  Status,
  NoRecords,
  Executiontime,
  MessageText,
  Lastchangedat
  
}
