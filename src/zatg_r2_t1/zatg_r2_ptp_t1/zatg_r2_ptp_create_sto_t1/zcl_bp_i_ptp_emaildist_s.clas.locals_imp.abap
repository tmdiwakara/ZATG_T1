CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'ZPTPEMAILDISTRIBUTIO'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'PtpEmailDistributio' table = 'ZPTP_EMAIL_RECIP' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_PTP_EMAILDIST_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR PtpEmailDistribuAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION PtpEmailDistribuAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR PtpEmailDistribuAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_PTP_EMAILDIST_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_I_PTP_EMAILDIST_S IN LOCAL MODE
    ENTITY PtpEmailDistribuAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_PtpEmailDistributio = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_I_PTP_EMAILDIST_S IN LOCAL MODE
      ENTITY PtpEmailDistribuAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_I_PTP_EMAILDIST_S IN LOCAL MODE
      ENTITY PtpEmailDistribuAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_PTP_EMAILDIST' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_I_PTP_EMAILDIST_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_I_PTP_EMAILDIST_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-PtpEmailDistribuAll INDEX 1 INTO DATA(all).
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
CLASS LHC_Z_I_PTP_EMAILDIST DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR PtpEmailDistributio~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR PtpEmailDistributio
        RESULT result,
      COPYPTPEMAILDISTRIBUTIO FOR MODIFY
        IMPORTING
          KEYS FOR ACTION PtpEmailDistributio~CopyPtpEmailDistributio,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR PtpEmailDistributio
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR PtpEmailDistributio
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_PTP_EMAILDIST IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_I_PTP_EMAILDIST_S.
    SELECT SINGLE TransportRequestID
      FROM ZPTP_EMAIL_R_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZPTP_EMAIL_RECIP'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-PtpEmailDistributio ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYPTPEMAILDISTRIBUTIO.
    DATA new_PtpEmailDistributio TYPE TABLE FOR CREATE Z_I_PTP_EMAILDIST_S\_PtpEmailDistributio.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-PtpEmailDistributio = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_I_PTP_EMAILDIST_S IN LOCAL MODE
      ENTITY PtpEmailDistributio
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_PtpEmailDistributio)
      FAILED DATA(read_failed).

    LOOP AT ref_PtpEmailDistributio ASSIGNING FIELD-SYMBOL(<ref_PtpEmailDistributio>).
      DATA(key) = keys[ KEY draft %TKY = <ref_PtpEmailDistributio>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_PtpEmailDistributio>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_PtpEmailDistributio>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_PtpEmailDistributio> EXCEPT
            CreatedAt
            CreatedBy
            LastChangedAt
            LastChangedBy
            LocalLastChangedAt
            SingletonID
            StudioLocId
        ) ) )
      ) TO new_PtpEmailDistributio ASSIGNING FIELD-SYMBOL(<new_PtpEmailDistributio>).
      <new_PtpEmailDistributio>-%TARGET[ 1 ]-StudioLocId = to_upper( key-%PARAM-StudioLocId ).
    ENDLOOP.

    MODIFY ENTITIES OF Z_I_PTP_EMAILDIST_S IN LOCAL MODE
      ENTITY PtpEmailDistribuAll CREATE BY \_PtpEmailDistributio
      FIELDS (
               StudioLocId
               EmailAddress
             ) WITH new_PtpEmailDistributio
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-PtpEmailDistributio = mapped_create-PtpEmailDistributio.
    INSERT LINES OF read_failed-PtpEmailDistributio INTO TABLE failed-PtpEmailDistributio.

    IF failed-PtpEmailDistributio IS INITIAL.
      reported-PtpEmailDistributio = VALUE #( FOR created IN mapped-PtpEmailDistributio (
                                                 %CID = created-%CID
                                                 %ACTION-CopyPtpEmailDistributio = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-PtpEmailDistribuAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-PtpEmailDistribuAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_PTP_EMAILDIST' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyPtpEmailDistributio = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyPtpEmailDistributio = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
