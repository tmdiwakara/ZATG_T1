CLASS LHC_RAP_TDAT_CTS DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      GET
        RETURNING
          VALUE(RESULT) TYPE REF TO IF_MBC_CP_RAP_TDAT_CTS.

ENDCLASS.

CLASS LHC_RAP_TDAT_CTS IMPLEMENTATION.
  METHOD GET.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'ZMDAMATERIALSEASONTA'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'MaterialSeasonTab' table = 'ZMDA_SEASONMATNR' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS LHC_Z_I_MDAMATERIALSEASONTAB_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR MaterialSeasoAll
        RESULT result,
      SELECTCUSTOMIZINGTRANSPTREQ FOR MODIFY
        IMPORTING
          KEYS FOR ACTION MaterialSeasoAll~SelectCustomizingTransptReq
        RESULT result,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR MaterialSeasoAll
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDAMATERIALSEASONTAB_S IMPLEMENTATION.
  METHOD GET_INSTANCE_FEATURES.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF Z_I_MdaMaterialSeasonTab_S IN LOCAL MODE
    ENTITY MaterialSeasoAll
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%IS_DRAFT = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %TKY = all[ 1 ]-%TKY
               %ACTION-edit = edit_flag
               %ASSOC-_MaterialSeasonTab = edit_flag
               %ACTION-SelectCustomizingTransptReq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD SELECTCUSTOMIZINGTRANSPTREQ.
    MODIFY ENTITIES OF Z_I_MdaMaterialSeasonTab_S IN LOCAL MODE
      ENTITY MaterialSeasoAll
        UPDATE FIELDS ( TransportRequestID HideTransport )
        WITH VALUE #( FOR key IN keys
                        ( %TKY               = key-%TKY
                          TransportRequestID = key-%PARAM-transportrequestid
                          HideTransport      = abap_false ) ).

    READ ENTITIES OF Z_I_MdaMaterialSeasonTab_S IN LOCAL MODE
      ENTITY MaterialSeasoAll
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %TKY   = entity-%TKY
                          %PARAM = entity ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_MATERIALSEASONTAB' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%UPDATE      = is_authorized.
    result-%ACTION-Edit = is_authorized.
    result-%ACTION-SelectCustomizingTransptReq = is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS LSC_Z_I_MDAMATERIALSEASONTAB_S DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_SAVER.
  PROTECTED SECTION.
    METHODS:
      SAVE_MODIFIED REDEFINITION,
      CLEANUP_FINALIZE REDEFINITION.
ENDCLASS.

CLASS LSC_Z_I_MDAMATERIALSEASONTAB_S IMPLEMENTATION.
  METHOD SAVE_MODIFIED.
    READ TABLE update-MaterialSeasoAll INDEX 1 INTO DATA(all).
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
CLASS LHC_Z_I_MDA_MATERIALSEASONTAB DEFINITION FINAL INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      VALIDATETRANSPORTREQUEST FOR VALIDATE ON SAVE
        IMPORTING
          KEYS FOR MaterialSeasonTab~ValidateTransportRequest,
      GET_GLOBAL_FEATURES FOR GLOBAL FEATURES
        IMPORTING
          REQUEST REQUESTED_FEATURES FOR MaterialSeasonTab
        RESULT result,
      COPYMATERIALSEASONTAB FOR MODIFY
        IMPORTING
          KEYS FOR ACTION MaterialSeasonTab~CopyMaterialSeasonTab,
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR MaterialSeasonTab
        RESULT result,
      GET_INSTANCE_FEATURES FOR INSTANCE FEATURES
        IMPORTING
          KEYS REQUEST requested_features FOR MaterialSeasonTab
        RESULT result.
ENDCLASS.

CLASS LHC_Z_I_MDA_MATERIALSEASONTAB IMPLEMENTATION.
  METHOD VALIDATETRANSPORTREQUEST.
    DATA change TYPE REQUEST FOR CHANGE Z_I_MdaMaterialSeasonTab_S.
    SELECT SINGLE TransportRequestID
      FROM ZMDA_SEASONM_D_S
      WHERE SingletonID = 1
      INTO @DATA(TransportRequestID).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = TransportRequestID
                                table             = 'ZMDA_SEASONMATNR'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-MaterialSeasonTab ) ).
  ENDMETHOD.
  METHOD GET_GLOBAL_FEATURES.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%UPDATE = edit_flag.
    result-%DELETE = edit_flag.
  ENDMETHOD.
  METHOD COPYMATERIALSEASONTAB.
    DATA new_MaterialSeasonTab TYPE TABLE FOR CREATE Z_I_MdaMaterialSeasonTab_S\_MaterialSeasonTab.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-MaterialSeasonTab = VALUE #( FOR fkey IN keys ( %TKY = fkey-%TKY ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF Z_I_MdaMaterialSeasonTab_S IN LOCAL MODE
      ENTITY MaterialSeasonTab
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_MaterialSeasonTab)
      FAILED DATA(read_failed).

    LOOP AT ref_MaterialSeasonTab ASSIGNING FIELD-SYMBOL(<ref_MaterialSeasonTab>).
      DATA(key) = keys[ KEY draft %TKY = <ref_MaterialSeasonTab>-%TKY ].
      DATA(key_cid) = key-%CID.
      APPEND VALUE #(
        %TKY-SingletonID = 1
        %IS_DRAFT = <ref_MaterialSeasonTab>-%IS_DRAFT
        %TARGET = VALUE #( (
          %CID = key_cid
          %IS_DRAFT = <ref_MaterialSeasonTab>-%IS_DRAFT
          %DATA = CORRESPONDING #( <ref_MaterialSeasonTab> EXCEPT
            CreatedBy
            CreatedDate
            LastChangedAt
            LastChangedBy
            LocalLastChangedAt
            Matnr
            SingletonID
            UploadId
        ) ) )
      ) TO new_MaterialSeasonTab ASSIGNING FIELD-SYMBOL(<new_MaterialSeasonTab>).
      <new_MaterialSeasonTab>-%TARGET[ 1 ]-UploadId = key-%PARAM-UploadId.
      <new_MaterialSeasonTab>-%TARGET[ 1 ]-Matnr = to_upper( key-%PARAM-Matnr ).
    ENDLOOP.

    MODIFY ENTITIES OF Z_I_MdaMaterialSeasonTab_S IN LOCAL MODE
      ENTITY MaterialSeasoAll CREATE BY \_MaterialSeasonTab
      FIELDS (
               UploadId
               Matnr
               FshSeasonYearOld
               FshSeasonOld
               FshCollectionOld
               FshThemeOld
               FshSeasonYear
               FshSeason
               FshCollection
               FshTheme
               SeasDept
               UploadDate
               UpdateTime
               UserId
               ProcStatus
               SeasonUpdateStatus
               SeasonUpdateDate
               SeasonUpdateTime
             ) WITH new_MaterialSeasonTab
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-MaterialSeasonTab = mapped_create-MaterialSeasonTab.
    INSERT LINES OF read_failed-MaterialSeasonTab INTO TABLE failed-MaterialSeasonTab.

    IF failed-MaterialSeasonTab IS INITIAL.
      reported-MaterialSeasonTab = VALUE #( FOR created IN mapped-MaterialSeasonTab (
                                                 %CID = created-%CID
                                                 %ACTION-CopyMaterialSeasonTab = if_abap_behv=>mk-on
                                                 %MSG = mbc_cp_api=>message( )->get_item_copied( )
                                                 %PATH-MaterialSeasoAll-%IS_DRAFT = created-%IS_DRAFT
                                                 %PATH-MaterialSeasoAll-SingletonID = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_MATERIALSEASONTAB' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%ACTION-CopyMaterialSeasonTab = is_authorized.
  ENDMETHOD.
  METHOD GET_INSTANCE_FEATURES.
    result = VALUE #( FOR row IN keys ( %TKY = row-%TKY
                                        %ACTION-CopyMaterialSeasonTab = COND #( WHEN row-%IS_DRAFT = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
