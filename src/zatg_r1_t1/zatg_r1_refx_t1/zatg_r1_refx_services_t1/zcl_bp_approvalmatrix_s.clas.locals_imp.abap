CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_REFX_APPROVALMATRIX'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'ApprovalMatrix' table = 'ZRE_SERV_WF' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_R_REFX_APPROVALMATRIX_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ApprovalMatrixAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ApprovalMatrixAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ApprovalMatrixAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_R_REFX_APPROVALMATRIX_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_R_REFX_APPROVALMATRIX_S IN LOCAL MODE
    ENTITY ApprovalMatrixAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_ApprovalMatrix = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_R_REFX_APPROVALMATRIX_S IN LOCAL MODE
      ENTITY ApprovalMatrixAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_R_REFX_APPROVALMATRIX_S IN LOCAL MODE
      ENTITY ApprovalMatrixAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_REFX_APPROVALMATRIX' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_R_REFX_APPROVALMATRIX_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_R_REFX_APPROVALMATRIX_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-ApprovalMatrixAll INDEX 1 INTO DATA(all).
    IF all-TransportRequestID IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-TransportRequestID
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_REFX_APPROVALMATRIX'
                                                                                                        maintenance_object = 'Z_BCM_REFX_APPROVALMATRIX' ).
    ENDIF.
  ENDMETHOD.
  METHOD CLEANUP_FINALIZE ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_REFX_APPROVALMATRIX DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR ApprovalMatrix~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR ApprovalMatrix
        RESULT result,
      COPYAPPROVALMATRIX FOR MODIFY
        IMPORTING
          KEYS FOR ACTION ApprovalMatrix~CopyApprovalMatrix,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ApprovalMatrix
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR ApprovalMatrix
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_REFX_APPROVALMATRIX IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_R_REFX_APPROVALMATRIX_S.
    SELECT SINGLE TransportRequestID
      FROM ZRE_SERV_WF_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZRE_SERV_WF'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-ApprovalMatrix ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYAPPROVALMATRIX.
    DATA new_ApprovalMatrix TYPE TABLE FOR CREATE Z_R_REFX_APPROVALMATRIX_S\_ApprovalMatrix.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-ApprovalMatrix = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_R_REFX_APPROVALMATRIX_S IN LOCAL MODE
      ENTITY ApprovalMatrix
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_ApprovalMatrix)
      FAILED DATA(read_failed).

    LOOP AT ref_ApprovalMatrix ASSIGNING FIELD-SYMBOL(<ref_ApprovalMatrix>).
      DATA(key) = keys[ KEY draft %TKY = <ref_ApprovalMatrix>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_ApprovalMatrix>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_ApprovalMatrix>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_ApprovalMatrix> EXCEPT

            ApprLevel
            Bukrs
            Condtype
            ContractType
            SingletonID
        ) ) )
      ) TO new_ApprovalMatrix ASSIGNING FIELD-SYMBOL(<new_ApprovalMatrix>).
      <new_ApprovalMatrix>-%TARGET[ 1 ]-Bukrs = to_upper( key-%PARAM-Bukrs ).
      <new_ApprovalMatrix>-%TARGET[ 1 ]-ContractType = to_upper( key-%PARAM-ContractType ).
      <new_ApprovalMatrix>-%TARGET[ 1 ]-Condtype = to_upper( key-%PARAM-Condtype ).
      <new_ApprovalMatrix>-%TARGET[ 1 ]-ApprLevel = key-%PARAM-ApprLevel.
    ENDLOOP.

    MODIFY ENTITIES OF Z_R_REFX_APPROVALMATRIX_S IN LOCAL MODE
      ENTITY ApprovalMatrixAll CREATE BY \_ApprovalMatrix
      FIELDS (
               Bukrs
               ContractType
               Condtype
               ApprLevel
               LimitMin
               LimitMax
               Localcurr
               User1
               CreatedBy
               CreatedAt
               LastChangedBy
               LastChangedAt
             ) WITH new_ApprovalMatrix
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-ApprovalMatrix = mapped_create-ApprovalMatrix.
    INSERT LINES OF read_failed-ApprovalMatrix INTO TABLE failed-ApprovalMatrix.

    IF failed-ApprovalMatrix IS INITIAL.
      reported-ApprovalMatrix = VALUE #( FOR created IN mapped-ApprovalMatrix (
                                                 %CID = created-%CID
                                                 %ACTION-CopyApprovalMatrix = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-ApprovalMatrixAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-ApprovalMatrixAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_REFX_APPROVALMATRIX' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyApprovalMatrix = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyApprovalMatrix = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
