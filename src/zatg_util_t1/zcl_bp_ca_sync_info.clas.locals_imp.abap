CLASS lsc_zr_ca_sync_info DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zr_ca_sync_info IMPLEMENTATION.

  METHOD save_modified.
      zcl_bp_ca_sync_info=>raise_sync( sync_info_event = VALUE #( ( Wricef = 'SO-I0008' Object = 'HJTSCode' EventType = 'JOB' EventType1 = 'JOB' ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS LHC_SYNCINFO DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_GLOBAL_AUTHORIZATIONS FOR INSTANCE AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR SyncInfo
        RESULT result,
      SynInfo FOR MODIFY
            IMPORTING keys FOR ACTION SyncInfo~SynInfo.
ENDCLASS.

CLASS LHC_SYNCINFO IMPLEMENTATION.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.
  METHOD SynInfo.

  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_ca_sync_info.

  PUBLIC SECTION.
    CLASS-METHODS On_Sync_Info
      IMPORTING syncifo_event TYPE zcl_bp_ca_sync_info=>event_syncinfo.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD On_Sync_Info.

    RAISE ENTITY EVENT zr_ca_sync_info~SyncInfoEvent
      FROM syncifo_event.

  ENDMETHOD.

ENDCLASS.
