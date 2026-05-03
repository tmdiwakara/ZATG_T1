CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'ZPTPSTUDIOSITES'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'PtpStudioSites' table = 'ZPTP_PARAM_SITES' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_PTP_STUDIOSITE_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR PtpStudioSitesAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION PtpStudioSitesAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR PtpStudioSitesAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_PTP_STUDIOSITE_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_I_PTP_StudioSite_S IN LOCAL MODE
    ENTITY PtpStudioSitesAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_PtpStudioSites = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_I_PTP_StudioSite_S IN LOCAL MODE
      ENTITY PtpStudioSitesAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_I_PTP_StudioSite_S IN LOCAL MODE
      ENTITY PtpStudioSitesAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_PTP_STUDIOSITE' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_I_PTP_STUDIOSITE_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_I_PTP_STUDIOSITE_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-PtpStudioSitesAll INDEX 1 INTO DATA(all).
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
CLASS LHC_Z_I_PTP_STUDIOSITE DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR PtpStudioSites~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR PtpStudioSites
        RESULT result,
      COPYPTPSTUDIOSITES FOR MODIFY
        IMPORTING
          KEYS FOR ACTION PtpStudioSites~CopyPtpStudioSites,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR PtpStudioSites
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR PtpStudioSites
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_PTP_STUDIOSITE IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_I_PTP_StudioSite_S.
    SELECT SINGLE TransportRequestID
      FROM ZPTP_PARAM_S_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZPTP_PARAM_SITES'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-PtpStudioSites ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYPTPSTUDIOSITES.
    DATA new_PtpStudioSites TYPE TABLE FOR CREATE Z_I_PTP_StudioSite_S\_PtpStudioSites.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-PtpStudioSites = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_I_PTP_StudioSite_S IN LOCAL MODE
      ENTITY PtpStudioSites
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_PtpStudioSites)
      FAILED DATA(read_failed).

    LOOP AT ref_PtpStudioSites ASSIGNING FIELD-SYMBOL(<ref_PtpStudioSites>).
      DATA(key) = keys[ KEY draft %TKY = <ref_PtpStudioSites>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_PtpStudioSites>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_PtpStudioSites>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_PtpStudioSites> EXCEPT
            CompanyCode
            CreatedAt
            CreatedBy
            LastChangedAt
            LastChangedBy
            LocalLastChangedAt
            PurchOrg
            SingletonID
            StoreLocId
            StudioLocId
        ) ) )
      ) TO new_PtpStudioSites ASSIGNING FIELD-SYMBOL(<new_PtpStudioSites>).
      <new_PtpStudioSites>-%TARGET[ 1 ]-CompanyCode = to_upper( key-%PARAM-CompanyCode ).
      <new_PtpStudioSites>-%TARGET[ 1 ]-PurchOrg = to_upper( key-%PARAM-PurchOrg ).
      <new_PtpStudioSites>-%TARGET[ 1 ]-StoreLocId = to_upper( key-%PARAM-StoreLocId ).
      <new_PtpStudioSites>-%TARGET[ 1 ]-StudioLocId = to_upper( key-%PARAM-StudioLocId ).
    ENDLOOP.

    MODIFY ENTITIES OF Z_I_PTP_StudioSite_S IN LOCAL MODE
      ENTITY PtpStudioSitesAll CREATE BY \_PtpStudioSites
      FIELDS (
               CompanyCode
               PurchOrg
               StoreLocId
               StudioLocId
             ) WITH new_PtpStudioSites
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-PtpStudioSites = mapped_create-PtpStudioSites.
    INSERT LINES OF read_failed-PtpStudioSites INTO TABLE failed-PtpStudioSites.

    IF failed-PtpStudioSites IS INITIAL.
      reported-PtpStudioSites = VALUE #( FOR created IN mapped-PtpStudioSites (
                                                 %CID = created-%CID
                                                 %ACTION-CopyPtpStudioSites = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-PtpStudioSitesAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-PtpStudioSitesAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_PTP_STUDIOSITE' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyPtpStudioSites = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyPtpStudioSites = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
