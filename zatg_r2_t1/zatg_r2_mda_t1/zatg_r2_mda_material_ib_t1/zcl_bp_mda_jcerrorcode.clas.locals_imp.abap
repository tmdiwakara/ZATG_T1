CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_MDA_JCERRORCODE'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'JimmyChooErrorCodeT' table = 'ZTMDA_JIMMY_ECOD' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_MDA_JCERRORCODE_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR JimmyChooErrorCoAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION JimmyChooErrorCoAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR JimmyChooErrorCoAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_MDA_JCERRORCODE_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_MDA_JCERRORCODE_S IN LOCAL MODE
    ENTITY JimmyChooErrorCoAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_JimmyChooErrorCodeT = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_MDA_JCERRORCODE_S IN LOCAL MODE
      ENTITY JimmyChooErrorCoAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_MDA_JCERRORCODE_S IN LOCAL MODE
      ENTITY JimmyChooErrorCoAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_JCERRORCODE' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_MDA_JCERRORCODE_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_MDA_JCERRORCODE_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-JimmyChooErrorCoAll INDEX 1 INTO DATA(all).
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
CLASS LHC_Z_I_MDA_JCERRORCODE DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR JimmyChooErrorCodeT~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR JimmyChooErrorCodeT
        RESULT result,
      COPYJIMMYCHOOERRORCODET FOR MODIFY
        IMPORTING
          KEYS FOR ACTION JimmyChooErrorCodeT~CopyJimmyChooErrorCodeT,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR JimmyChooErrorCodeT
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR JimmyChooErrorCodeT
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDA_JCERRORCODE IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_MDA_JCERRORCODE_S.
    SELECT SINGLE TransportRequestID
      FROM ZTMDA_JIMMY__D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZTMDA_JIMMY_ECOD'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-JimmyChooErrorCodeT ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYJIMMYCHOOERRORCODET.
    DATA new_JimmyChooErrorCodeT TYPE TABLE FOR CREATE Z_R_MDA_JCERRORCODE_S\_JimmyChooErrorCodeT.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-JimmyChooErrorCodeT = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_MDA_JCERRORCODE_S IN LOCAL MODE
      ENTITY JimmyChooErrorCodeT
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_JimmyChooErrorCodeT)
      FAILED DATA(read_failed).

    LOOP AT ref_JimmyChooErrorCodeT ASSIGNING FIELD-SYMBOL(<ref_JimmyChooErrorCodeT>).
      DATA(key) = keys[ KEY draft %TKY = <ref_JimmyChooErrorCodeT>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_JimmyChooErrorCodeT>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_JimmyChooErrorCodeT>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_JimmyChooErrorCodeT> EXCEPT
            CreatedAt
            CreatedBy
            LastChangedAt
            LastChangedBy
            LocalLastChangedAt
            SingletonID
            ZeeeorCode
        ) ) )
      ) TO new_JimmyChooErrorCodeT ASSIGNING FIELD-SYMBOL(<new_JimmyChooErrorCodeT>).
      <new_JimmyChooErrorCodeT>-%TARGET[ 1 ]-ZeeeorCode = key-%PARAM-ZeeeorCode.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_MDA_JCERRORCODE_S IN LOCAL MODE
      ENTITY JimmyChooErrorCoAll CREATE BY \_JimmyChooErrorCodeT
      FIELDS (
               ZeeeorCode
               ZerrorDesc
               ZfieldId
               Zteam
             ) WITH new_JimmyChooErrorCodeT
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-JimmyChooErrorCodeT = mapped_create-JimmyChooErrorCodeT.
    INSERT LINES OF read_failed-JimmyChooErrorCodeT INTO TABLE failed-JimmyChooErrorCodeT.

    IF failed-JimmyChooErrorCodeT IS INITIAL.
      reported-JimmyChooErrorCodeT = VALUE #( FOR created IN mapped-JimmyChooErrorCodeT (
                                                 %CID = created-%CID
                                                 %ACTION-CopyJimmyChooErrorCodeT = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-JimmyChooErrorCoAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-JimmyChooErrorCoAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_JCERRORCODE' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyJimmyChooErrorCodeT = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyJimmyChooErrorCodeT = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
