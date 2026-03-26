CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_OTC_DOCSTPARA'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'ParametersForDocume' table = 'ZOTC_DOC_ST_PARA' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_OTC_DOCSTPARA_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ParametersForDocAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ParametersForDocAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ParametersForDocAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_OTC_DOCSTPARA_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_OTC_DOCSTPARA_S IN LOCAL MODE
    ENTITY ParametersForDocAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_ParametersForDocume = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_OTC_DOCSTPARA_S IN LOCAL MODE
      ENTITY ParametersForDocAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_OTC_DOCSTPARA_S IN LOCAL MODE
      ENTITY ParametersForDocAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_DOCSTPARA' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_OTC_DOCSTPARA_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_OTC_DOCSTPARA_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-ParametersForDocAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_OTC_DOCSTPARA'
                                                                                                        maintenance_object = 'Z_BCM_OTC_DOCSTPARA' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_OTC_DOCSTPARA DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR ParametersForDocume~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR ParametersForDocume
        RESULT result,
      COPYPARAMETERSFORDOCUME FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ParametersForDocume~CopyParametersForDocume,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ParametersForDocume
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ParametersForDocume
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_OTC_DOCSTPARA IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_OTC_DOCSTPARA_S.
    SELECT SINGLE TransportRequestID
      FROM ZOTC_DOC_ST__D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZOTC_DOC_ST_PARA'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-ParametersForDocume ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYPARAMETERSFORDOCUME.
    DATA new_ParametersForDocume TYPE TABLE FOR CREATE Z_R_OTC_DOCSTPARA_S\_ParametersForDocume.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-ParametersForDocume = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_OTC_DOCSTPARA_S IN LOCAL MODE
      ENTITY ParametersForDocume
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_ParametersForDocume)
      FAILED DATA(read_failed).

    LOOP AT ref_ParametersForDocume ASSIGNING FIELD-SYMBOL(<ref_ParametersForDocume>).
      DATA(key) = keys[ KEY draft %TKY = <ref_ParametersForDocume>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_ParametersForDocume>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_ParametersForDocume>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_ParametersForDocume> EXCEPT

            BoundApp
            DocCategory
            Param
            SeqNo
            SingletonID
            Status
        ) ) )
      ) TO new_ParametersForDocume ASSIGNING FIELD-SYMBOL(<new_ParametersForDocume>).
      <new_ParametersForDocume>-%TARGET[ 1 ]-BoundApp = to_upper( key-%PARAM-BoundApp ).
      <new_ParametersForDocume>-%TARGET[ 1 ]-DocCategory = key-%PARAM-DocCategory.
      <new_ParametersForDocume>-%TARGET[ 1 ]-Status = to_upper( key-%PARAM-Status ).
      <new_ParametersForDocume>-%TARGET[ 1 ]-Param = to_upper( key-%PARAM-Param ).
      <new_ParametersForDocume>-%TARGET[ 1 ]-SeqNo = key-%PARAM-SeqNo.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_OTC_DOCSTPARA_S IN LOCAL MODE
      ENTITY ParametersForDocAll CREATE BY \_ParametersForDocume
      FIELDS (
               BoundApp
               DocCategory
               Status
               Param
               SeqNo
               Value
               CreatedBy
               CreatedAt
               LastChangedBy
               LastChangedAt
             ) WITH new_ParametersForDocume
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-ParametersForDocume = mapped_create-ParametersForDocume.
    INSERT LINES OF read_failed-ParametersForDocume INTO TABLE failed-ParametersForDocume.

    IF failed-ParametersForDocume IS INITIAL.
      reported-ParametersForDocume = VALUE #( FOR created IN mapped-ParametersForDocume (
                                                 %CID = created-%CID
                                                 %ACTION-CopyParametersForDocume = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-ParametersForDocAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-ParametersForDocAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_DOCSTPARA' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyParametersForDocume = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyParametersForDocume = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
