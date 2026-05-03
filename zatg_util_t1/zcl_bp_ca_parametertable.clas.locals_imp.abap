CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_CA_PARAMETER'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'ParameterTable' table = 'ZCA_PARAMETER' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_CA_PARAMETERTABLE_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ParameterTableAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ParameterTableAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ParameterTableAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_CA_PARAMETERTABLE_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_CA_PARAMETERTABLE_S IN LOCAL MODE
    ENTITY ParameterTableAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_ParameterTable = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_CA_PARAMETERTABLE_S IN LOCAL MODE
      ENTITY ParameterTableAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_CA_PARAMETERTABLE_S IN LOCAL MODE
      ENTITY ParameterTableAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_CA_PARAMETERTABLE' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_CA_PARAMETERTABLE_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_CA_PARAMETERTABLE_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-ParameterTableAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_CA_PARAMETERTABLE'
                                                                                                        maintenance_object = 'Z_BCM_CA_PARAMETER' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_CA_PARAMETERTABLE DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR ParameterTable~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR ParameterTable
        RESULT result,
      COPYPARAMETERTABLE FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ParameterTable~CopyParameterTable,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ParameterTable
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ParameterTable
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_CA_PARAMETERTABLE IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_CA_PARAMETERTABLE_S.
    SELECT SINGLE TransportRequestID
      FROM ZCA_PARAMETE_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZCA_PARAMETER'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-ParameterTable ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYPARAMETERTABLE.
    DATA new_ParameterTable TYPE TABLE FOR CREATE Z_R_CA_PARAMETERTABLE_S\_ParameterTable.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-ParameterTable = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_CA_PARAMETERTABLE_S IN LOCAL MODE
      ENTITY ParameterTable
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_ParameterTable)
      FAILED DATA(read_failed).

    LOOP AT ref_ParameterTable ASSIGNING FIELD-SYMBOL(<ref_ParameterTable>).
      DATA(key) = keys[ KEY draft %TKY = <ref_ParameterTable>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_ParameterTable>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_ParameterTable>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_ParameterTable> EXCEPT

            ActionCode
            PropSeq
            RicefId
            SingletonID
        ) ) )
      ) TO new_ParameterTable ASSIGNING FIELD-SYMBOL(<new_ParameterTable>).
      <new_ParameterTable>-%TARGET[ 1 ]-RicefId = key-%PARAM-RicefId.
      <new_ParameterTable>-%TARGET[ 1 ]-ActionCode = key-%PARAM-ActionCode.
      <new_ParameterTable>-%TARGET[ 1 ]-PropSeq = key-%PARAM-PropSeq.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_CA_PARAMETERTABLE_S IN LOCAL MODE
      ENTITY ParameterTableAll CREATE BY \_ParameterTable
      FIELDS (
               RicefId
               ActionCode
               PropSeq
               PropName1
               PropertyVal1
               PropName2
               PropertyVal2
               PropName3
               PropertyVal3
               PropName4
               PropertyVal4
               PropName5
               PropertyVal5
               PropertyData
               ParaComment
               Owner
               CreatedBy
               CreatedAt
               LastChangedBy
               LastChangedAt
             ) WITH new_ParameterTable
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-ParameterTable = mapped_create-ParameterTable.
    INSERT LINES OF read_failed-ParameterTable INTO TABLE failed-ParameterTable.

    IF failed-ParameterTable IS INITIAL.
      reported-ParameterTable = VALUE #( FOR created IN mapped-ParameterTable (
                                                 %CID = created-%CID
                                                 %ACTION-CopyParameterTable = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-ParameterTableAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-ParameterTableAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_CA_PARAMETERTABLE' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyParameterTable = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyParameterTable = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
