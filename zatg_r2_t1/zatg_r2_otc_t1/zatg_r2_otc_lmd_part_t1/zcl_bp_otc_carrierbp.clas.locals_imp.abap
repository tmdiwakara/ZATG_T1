CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_OTC_CARRIERBP'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'CarrierBpCode' table = 'ZOTC_CARI_BPCODE' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_OYC_CARRIERBP_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR CarrierBpCodeAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION CarrierBpCodeAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR CarrierBpCodeAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_OYC_CARRIERBP_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_OYC_CARRIERBP_S IN LOCAL MODE
    ENTITY CarrierBpCodeAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_CarrierBpCode = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_OYC_CARRIERBP_S IN LOCAL MODE
      ENTITY CarrierBpCodeAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_OYC_CARRIERBP_S IN LOCAL MODE
      ENTITY CarrierBpCodeAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OYC_CARRIERBP' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_OYC_CARRIERBP_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_OYC_CARRIERBP_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-CarrierBpCodeAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_OYC_CARRIERBP'
                                                                                                        maintenance_object = 'Z_BCM_OTC_CARRIERBP' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_OYC_CARRIERBP DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR CarrierBpCode~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR CarrierBpCode
        RESULT result,
      COPYCARRIERBPCODE FOR MODIFY
        IMPORTING
          KEYS FOR ACTION CarrierBpCode~CopyCarrierBpCode,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR CarrierBpCode
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR CarrierBpCode
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_OYC_CARRIERBP IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_OYC_CARRIERBP_S.
    SELECT SINGLE TransportRequestID
      FROM ZOTC_CARI_BP_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).

    IF SY-SUBRC NE 0.
    CLEAR :TransportRequestID.
    ENDIF.
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZOTC_CARI_BPCODE'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-CarrierBpCode ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYCARRIERBPCODE.
    DATA new_CarrierBpCode TYPE TABLE FOR CREATE Z_R_OYC_CARRIERBP_S\_CarrierBpCode.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-CarrierBpCode = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_OYC_CARRIERBP_S IN LOCAL MODE
      ENTITY CarrierBpCode
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_CarrierBpCode)
      FAILED DATA(read_failed).

    LOOP AT ref_CarrierBpCode ASSIGNING FIELD-SYMBOL(<ref_CarrierBpCode>).
      DATA(key) = keys[ KEY draft %TKY = <ref_CarrierBpCode>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_CarrierBpCode>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_CarrierBpCode>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_CarrierBpCode> EXCEPT

            CarrierCode
            Createdat
            Createdby
            Lastchangedat
            Lastchangedby
            SingletonID
            SlNo
        ) ) )
      ) TO new_CarrierBpCode ASSIGNING FIELD-SYMBOL(<new_CarrierBpCode>).
      <new_CarrierBpCode>-%TARGET[ 1 ]-SlNo = key-%PARAM-SlNo.
      <new_CarrierBpCode>-%TARGET[ 1 ]-CarrierCode = key-%PARAM-CarrierCode.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_OYC_CARRIERBP_S IN LOCAL MODE
      ENTITY CarrierBpCodeAll CREATE BY \_CarrierBpCode
      FIELDS (
               SlNo
               CarrierCode
               Carrier
               BpCode
             ) WITH new_CarrierBpCode
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-CarrierBpCode = mapped_create-CarrierBpCode.
    INSERT LINES OF read_failed-CarrierBpCode INTO TABLE failed-CarrierBpCode.

    IF failed-CarrierBpCode IS INITIAL.
      reported-CarrierBpCode = VALUE #( FOR created IN mapped-CarrierBpCode (
                                                 %CID = created-%CID
                                                 %ACTION-CopyCarrierBpCode = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-CarrierBpCodeAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-CarrierBpCodeAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OYC_CARRIERBP' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyCarrierBpCode = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyCarrierBpCode = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
