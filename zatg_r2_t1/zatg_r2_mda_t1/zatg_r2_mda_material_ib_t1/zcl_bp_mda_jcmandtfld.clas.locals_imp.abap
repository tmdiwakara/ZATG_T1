CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_MDA_JCMANDTFLD'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'JimmyChooMandatoryF' table = 'ZTMDA_JIMMY_MFLD' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_MDA_JCMANDTFLD_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR JimmyChooMandatoAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION JimmyChooMandatoAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR JimmyChooMandatoAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDA_JCMANDTFLD_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_I_MDA_JCMANDTFLD_S IN LOCAL MODE
    ENTITY JimmyChooMandatoAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_JimmyChooMandatoryF = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_I_MDA_JCMANDTFLD_S IN LOCAL MODE
      ENTITY JimmyChooMandatoAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_I_MDA_JCMANDTFLD_S IN LOCAL MODE
      ENTITY JimmyChooMandatoAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_JCMANDTFLD' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_I_MDA_JCMANDTFLD_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_I_MDA_JCMANDTFLD_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-JimmyChooMandatoAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_MDA_JCMANDTFLD'
                                                                                                        maintenance_object = 'Z_BCM_MDA_JCMANDTFLD' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_MDA_JCMANDTFLD DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR JimmyChooMandatoryF~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR JimmyChooMandatoryF
        RESULT result,
      COPYJIMMYCHOOMANDATORYF FOR MODIFY
        IMPORTING
          KEYS FOR ACTION JimmyChooMandatoryF~CopyJimmyChooMandatoryF,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR JimmyChooMandatoryF
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR JimmyChooMandatoryF
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDA_JCMANDTFLD IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_I_MDA_JCMANDTFLD_S.
    SELECT SINGLE TransportRequestID
      FROM ZTMDA_JIMMF__D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZTMDA_JIMMY_MFLD'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-JimmyChooMandatoryF ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYJIMMYCHOOMANDATORYF.
    DATA new_JimmyChooMandatoryF TYPE TABLE FOR CREATE Z_I_MDA_JCMANDTFLD_S\_JimmyChooMandatoryF.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-JimmyChooMandatoryF = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_I_MDA_JCMANDTFLD_S IN LOCAL MODE
      ENTITY JimmyChooMandatoryF
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_JimmyChooMandatoryF)
      FAILED DATA(read_failed).

    LOOP AT ref_JimmyChooMandatoryF ASSIGNING FIELD-SYMBOL(<ref_JimmyChooMandatoryF>).
      DATA(key) = keys[ KEY draft %TKY = <ref_JimmyChooMandatoryF>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_JimmyChooMandatoryF>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_JimmyChooMandatoryF>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_JimmyChooMandatoryF> EXCEPT

            SingletonID
            ZfldName
        ) ) )
      ) TO new_JimmyChooMandatoryF ASSIGNING FIELD-SYMBOL(<new_JimmyChooMandatoryF>).
      <new_JimmyChooMandatoryF>-%TARGET[ 1 ]-ZfldName = key-%PARAM-ZfldName.
    ENDLOOP.

    MODIFY ENTITIES OF Z_I_MDA_JCMANDTFLD_S IN LOCAL MODE
      ENTITY JimmyChooMandatoAll CREATE BY \_JimmyChooMandatoryF
      FIELDS (
               ZfldName
               Zmandatory
             ) WITH new_JimmyChooMandatoryF
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-JimmyChooMandatoryF = mapped_create-JimmyChooMandatoryF.
    INSERT LINES OF read_failed-JimmyChooMandatoryF INTO TABLE failed-JimmyChooMandatoryF.

    IF failed-JimmyChooMandatoryF IS INITIAL.
      reported-JimmyChooMandatoryF = VALUE #( FOR created IN mapped-JimmyChooMandatoryF (
                                                 %CID = created-%CID
                                                 %ACTION-CopyJimmyChooMandatoryF = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-JimmyChooMandatoAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-JimmyChooMandatoAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_JCMANDTFLD' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyJimmyChooMandatoryF = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyJimmyChooMandatoryF = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
