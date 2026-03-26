CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'ZPPMPROJCSTRPTSTAT'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'PROJCSTRPTSTAT' table = 'ZPPM_VRSTATUS' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_PPM_PROJCSTRPTSTAT_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR PROJCSTRPTSTATALL
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION PROJCSTRPTSTATALL~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR PROJCSTRPTSTATALL
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_PPM_PROJCSTRPTSTAT_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_I_PPM_PROJCSTRPTSTAT_S IN LOCAL MODE
    ENTITY PROJCSTRPTSTATALL
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_PROJCSTRPTSTAT = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_I_PPM_PROJCSTRPTSTAT_S IN LOCAL MODE
      ENTITY PROJCSTRPTSTATALL
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_I_PPM_PROJCSTRPTSTAT_S IN LOCAL MODE
      ENTITY PROJCSTRPTSTATALL
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_PPM_PROJCSTRPTSTAT' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_I_PPM_PROJCSTRPTSTAT_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_I_PPM_PROJCSTRPTSTAT_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-PROJCSTRPTSTATALL INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_PPM_PROJCSTRPTSTAT DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR PROJCSTRPTSTAT~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR PROJCSTRPTSTAT
        RESULT result,
      COPYPROJCSTRPTSTAT FOR MODIFY
        IMPORTING
          KEYS FOR ACTION PROJCSTRPTSTAT~CopyPROJCSTRPTSTAT,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR PROJCSTRPTSTAT
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR PROJCSTRPTSTAT
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_PPM_PROJCSTRPTSTAT IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_I_PPM_PROJCSTRPTSTAT_S.
    SELECT SINGLE TransportRequestID
      FROM ZPPM_VRSTATU_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZPPM_VRSTATUS'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-PROJCSTRPTSTAT ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYPROJCSTRPTSTAT.
    DATA new_PROJCSTRPTSTAT TYPE TABLE FOR CREATE Z_I_PPM_PROJCSTRPTSTAT_S\_PROJCSTRPTSTAT.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-PROJCSTRPTSTAT = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_I_PPM_PROJCSTRPTSTAT_S IN LOCAL MODE
      ENTITY PROJCSTRPTSTAT
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_PROJCSTRPTSTAT)
      FAILED DATA(read_failed).

    LOOP AT ref_PROJCSTRPTSTAT ASSIGNING FIELD-SYMBOL(<ref_PROJCSTRPTSTAT>).
      DATA(key) = keys[ KEY draft %TKY = <ref_PROJCSTRPTSTAT>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_PROJCSTRPTSTAT>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_PROJCSTRPTSTAT>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_PROJCSTRPTSTAT> EXCEPT
            CreatedAt
            CreatedBy
            LastChangedAt
            LastChangedBy
            LocalLastChangedAt
            SingletonID
            VrStatus
        ) ) )
      ) TO new_PROJCSTRPTSTAT ASSIGNING FIELD-SYMBOL(<new_PROJCSTRPTSTAT>).
      <new_PROJCSTRPTSTAT>-%TARGET[ 1 ]-VrStatus = key-%PARAM-VrStatus.
    ENDLOOP.

    MODIFY ENTITIES OF Z_I_PPM_PROJCSTRPTSTAT_S IN LOCAL MODE
      ENTITY PROJCSTRPTSTATALL CREATE BY \_PROJCSTRPTSTAT
      FIELDS (
               VrStatus
               Descr
             ) WITH new_PROJCSTRPTSTAT
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-PROJCSTRPTSTAT = mapped_create-PROJCSTRPTSTAT.
    INSERT LINES OF read_failed-PROJCSTRPTSTAT INTO TABLE failed-PROJCSTRPTSTAT.

    IF failed-PROJCSTRPTSTAT IS INITIAL.
      reported-PROJCSTRPTSTAT = VALUE #( FOR created IN mapped-PROJCSTRPTSTAT (
                                                 %CID = created-%CID
                                                 %ACTION-CopyPROJCSTRPTSTAT = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-PROJCSTRPTSTATALL-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-PROJCSTRPTSTATALL-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_PPM_PROJCSTRPTSTAT' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyPROJCSTRPTSTAT = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyPROJCSTRPTSTAT = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
