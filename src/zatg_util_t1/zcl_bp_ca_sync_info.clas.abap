class ZCL_BP_CA_SYNC_INFO definition
  public
  abstract
  final
  for behavior of ZR_CA_SYNC_INFO .

  PUBLIC SECTION.
    TYPES  event_syncinfo TYPE TABLE FOR EVENT zr_ca_sync_info~SyncInfoEvent.

    CLASS-METHODS raise_sync
      IMPORTING sync_info_event TYPE  event_syncinfo.
protected section.
private section.
ENDCLASS.



CLASS ZCL_BP_CA_SYNC_INFO IMPLEMENTATION.
  METHOD raise_sync.
     lcl_event_handler=>on_sync_info( sync_info_event ).
  ENDMETHOD.
ENDCLASS.
