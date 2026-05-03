@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '##GENERATED Interface Sync Log'
define root view entity ZR_CA_SYNC_INFO
  as select from zca_sync_info as SyncInfo
{
      @Event.context.attribute: 'xsapgmstatus'
  key wricef             as Wricef,
  key object             as Object,
  key event_type         as EventType,
      last_sync_date     as LastSyncDate,
      last_sync_time     as LastSyncTime,
      sub_type           as SubType,
      status             as Status,
      no_records         as NoRecords,
      executiontime      as Executiontime,
      message_text       as MessageText,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat      as Lastchangedat,
      @Semantics.systemDateTime.lastChangedAt: true
      locallastchangedat as Locallastchangedat

}
