CLASS lhc_rap_tdat_cts DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      get
        RETURNING
          VALUE(result) TYPE REF TO if_mbc_cp_rap_tdat_cts.

ENDCLASS.

CLASS lhc_rap_tdat_cts IMPLEMENTATION.
  METHOD get.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_MDA_PRODREGSTATUS'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'ProdRegStatus' table = 'ZPRODREGSTATUS' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS lhc_z_r_mda_prodregstatus_s DEFINITION FINAL INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING
                  keys   REQUEST requested_features FOR prodregstatusall
        RESULT    result,
      selectcustomizingtransptreq FOR MODIFY
        IMPORTING
                  keys   FOR ACTION prodregstatusall~selectcustomizingtransptreq
        RESULT    result,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR prodregstatusall
        RESULT result.
ENDCLASS.

CLASS lhc_z_r_mda_prodregstatus_s IMPLEMENTATION.
  METHOD get_instance_features.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          lv_edit_flag         TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      lv_edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF z_r_mda_prodregstatus_s IN LOCAL MODE
    ENTITY prodregstatusall
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%is_draft = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %tky = all[ 1 ]-%tky
               %action-edit = lv_edit_flag
               %assoc-_prodregstatus = lv_edit_flag
               %action-selectcustomizingtransptreq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD selectcustomizingtransptreq.
    MODIFY ENTITIES OF z_r_mda_prodregstatus_s IN LOCAL MODE
      ENTITY prodregstatusall
        UPDATE FIELDS ( transportrequestid hidetransport )
        WITH VALUE #( FOR key IN keys
                        ( %tky               = key-%tky
                          transportrequestid = key-%param-transportrequestid
                          hidetransport      = abap_false ) ).

    READ ENTITIES OF z_r_mda_prodregstatus_s IN LOCAL MODE
      ENTITY prodregstatusall
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %tky   = entity-%tky
                          %param = entity ) ).
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_PRODREGSTATUS' ID 'ACTVT' FIELD '02'.
    DATA(lv_is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%update      = lv_is_authorized.
    result-%action-edit = lv_is_authorized.
    result-%action-selectcustomizingtransptreq = lv_is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS lcl_z_r_mda_prodregstatus_s DEFINITION FINAL INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS:
      save_modified REDEFINITION,
      cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lcl_z_r_mda_prodregstatus_s IMPLEMENTATION.
  METHOD save_modified.
    READ TABLE update-prodregstatusall INDEX 1 INTO DATA(all).
    IF all-transportrequestid IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-transportrequestid
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) ).
    ENDIF.
  ENDMETHOD.
  METHOD cleanup_finalize ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS lhc_z_i_mda_prodregstatus DEFINITION FINAL INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      validatetransportrequest FOR VALIDATE ON SAVE
        IMPORTING
          keys FOR prodregstatus~validatetransportrequest,
      get_global_features FOR GLOBAL FEATURES
        IMPORTING
        REQUEST requested_features FOR prodregstatus
        RESULT result,
      copyprodregstatus FOR MODIFY
        IMPORTING
          keys FOR ACTION prodregstatus~copyprodregstatus,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR prodregstatus
        RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING
                  keys   REQUEST requested_features FOR prodregstatus
        RESULT    result.
ENDCLASS.

CLASS lhc_z_i_mda_prodregstatus IMPLEMENTATION.
  METHOD validatetransportrequest.
    DATA change TYPE REQUEST FOR CHANGE z_r_mda_prodregstatus_s.
    SELECT SINGLE transportrequestid
      FROM zprodregstat_d_s
      WHERE singletonid = 1
      INTO @DATA(transportrequestid).

    IF sy-subrc = 0.
      lhc_rap_tdat_cts=>get( )->validate_changes(
                                  transport_request = transportrequestid
                                  table             = 'ZPRODREGSTATUS'
                                  keys              = REF #( keys )
                                  reported          = REF #( reported )
                                  failed            = REF #( failed )
                                  change            = REF #( change-prodregstatus ) ).
    ENDIF.
  ENDMETHOD.
  METHOD get_global_features.
    DATA lv_edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      lv_edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result-%update = lv_edit_flag.
    result-%delete = lv_edit_flag.
  ENDMETHOD.
  METHOD copyprodregstatus.
    DATA lv_new_prodregstatus TYPE TABLE FOR CREATE z_r_mda_prodregstatus_s\_prodregstatus.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-prodregstatus = VALUE #( FOR fkey IN keys ( %tky = fkey-%tky ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF z_r_mda_prodregstatus_s IN LOCAL MODE
      ENTITY prodregstatus
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_prodregstatus)
      FAILED DATA(read_failed).

    LOOP AT ref_prodregstatus ASSIGNING FIELD-SYMBOL(<ref_prodregstatus>).
      DATA(key) = keys[ KEY draft %tky = <ref_prodregstatus>-%tky ].
      DATA(key_cid) = key-%cid.
      APPEND VALUE #(
        %tky-singletonid = 1
        %is_draft = <ref_prodregstatus>-%is_draft
        %target = VALUE #( (
          %cid = key_cid
          %is_draft = <ref_prodregstatus>-%is_draft
          %data = CORRESPONDING #( <ref_prodregstatus> EXCEPT
            createdat
            createdby
            lastchangedat
            lastchangedby
            locallastchangedat
            regstatus
            singletonid
        ) ) )
      ) TO lv_new_prodregstatus ASSIGNING FIELD-SYMBOL(<new_prodregstatus>).
      <new_prodregstatus>-%target[ 1 ]-regstatus = to_upper( key-%param-regstatus ).
    ENDLOOP.

    MODIFY ENTITIES OF z_r_mda_prodregstatus_s IN LOCAL MODE
      ENTITY prodregstatusall CREATE BY \_prodregstatus
      FIELDS (
               regstatus
               description
             ) WITH lv_new_prodregstatus
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-prodregstatus = mapped_create-prodregstatus.
    INSERT LINES OF read_failed-prodregstatus INTO TABLE failed-prodregstatus.

    IF failed-prodregstatus IS INITIAL.
      reported-prodregstatus = VALUE #( FOR created IN mapped-prodregstatus (
                                                 %cid = created-%cid
                                                 %action-copyprodregstatus = if_abap_behv=>mk-on
                                                 %msg = mbc_cp_api=>message( )->get_item_copied( )
                                                 %path-prodregstatusall-%is_draft = created-%is_draft
                                                 %path-prodregstatusall-singletonid = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_MDA_PRODREGSTATUS' ID 'ACTVT' FIELD '02'.
    DATA(lv_is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%action-copyprodregstatus = lv_is_authorized.
  ENDMETHOD.
  METHOD get_instance_features.
    result = VALUE #( FOR row IN keys ( %tky = row-%tky
                                        %action-copyprodregstatus = COND #( WHEN row-%is_draft = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
