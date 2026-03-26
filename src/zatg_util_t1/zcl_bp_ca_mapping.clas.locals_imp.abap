CLASS lhc_rap_tdat_cts DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      get
        RETURNING
          VALUE(result) TYPE REF TO if_mbc_cp_rap_tdat_cts.

ENDCLASS.

CLASS lhc_rap_tdat_cts IMPLEMENTATION.
  METHOD get.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_CA_MAPPING'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'Mapping' table = 'ZCA_MAPPINGTAB' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS lhc_z_i_ca_mapping_s DEFINITION FINAL INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING
                  keys   REQUEST requested_features FOR mappings
        RESULT    result,
      selectcustomizingtransptreq FOR MODIFY
        IMPORTING
                  keys   FOR ACTION mappings~selectcustomizingtransptreq
        RESULT    result,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR mappings
        RESULT result.
ENDCLASS.

CLASS lhc_z_i_ca_mapping_s IMPLEMENTATION.
  METHOD get_instance_features.
    DATA: selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-enabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      selecttransport_flag = if_abap_behv=>fc-o-enabled.
    ENDIF.
    READ ENTITIES OF z_i_ca_mapping_s IN LOCAL MODE
    ENTITY mappings
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(all).
    IF all[ 1 ]-%is_draft = if_abap_behv=>mk-off.
      selecttransport_flag = if_abap_behv=>fc-o-enabled.
    ENDIF.
    result = VALUE #( (
               %tky = all[ 1 ]-%tky
               %action-edit = edit_flag
               %assoc-_mapping = edit_flag
               %action-selectcustomizingtransptreq = selecttransport_flag ) ).
  ENDMETHOD.
  METHOD selectcustomizingtransptreq.
    MODIFY ENTITIES OF z_i_ca_mapping_s IN LOCAL MODE
      ENTITY mappings
        UPDATE FIELDS ( transportrequestid hidetransport )
        WITH VALUE #( FOR key IN keys
                        ( %tky               = key-%tky
                          transportrequestid = key-%param-transportrequestid
                          hidetransport      = abap_false ) ).

    READ ENTITIES OF z_i_ca_mapping_s IN LOCAL MODE
      ENTITY mappings
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(entities).
    result = VALUE #( FOR entity IN entities
                        ( %tky   = entity-%tky
                          %param = entity ) ).
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_CA_MAPPING' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%update      = if_abap_behv=>auth-allowed.
    result-%action-edit = if_abap_behv=>auth-allowed.
    result-%action-selectcustomizingtransptreq = if_abap_behv=>auth-allowed.
  ENDMETHOD.
ENDCLASS.
CLASS lsc_z_i_ca_mapping_s DEFINITION FINAL INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS:
      save_modified REDEFINITION,
      cleanup_finalize REDEFINITION.
  PRIVATE SECTION.
    METHODS process_mapping
      IMPORTING
        it_mapping       TYPE data
        iv_event_type    TYPE c
      CHANGING
        ct_event_payload TYPE zcl_bp_ca_mapping=>gty_event_info.

ENDCLASS.

CLASS lsc_z_i_ca_mapping_s IMPLEMENTATION.
  METHOD save_modified.
    DATA: lt_event_payload TYPE zcl_bp_ca_mapping=>gty_event_info.

    READ TABLE update-mappings INDEX 1 INTO DATA(all).
    IF all-transportrequestid IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = all-transportrequestid
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_CA_MAPPING'
                                                                                                        maintenance_object = 'Z_BCM_CA_MAPPING' ).
    ENDIF.

    "Event
    me->process_mapping( EXPORTING it_mapping = create-mapping iv_event_type = 'C' CHANGING ct_event_payload = lt_event_payload ).
    me->process_mapping( EXPORTING it_mapping = update-mapping iv_event_type = 'U' CHANGING ct_event_payload = lt_event_payload ).

    IF lt_event_payload IS NOT INITIAL.
      zcl_bp_ca_mapping=>raise_event( it_event_info = lt_event_payload ).
    ENDIF.

  ENDMETHOD.

  METHOD cleanup_finalize ##NEEDED.
  ENDMETHOD.

  METHOD process_mapping.
    DATA: lv_comp       TYPE STANDARD TABLE OF z_i_ca_mapping WITH EMPTY KEY,
          ls_saved_bapp TYPE zboundary_app,
          ls_saved_skey TYPE zsap_app_value,
          ls_saved_bkey TYPE zboundary_app_value.
    FIELD-SYMBOLS: <fs_save_mapping> TYPE z_i_ca_mapping.
    lv_comp = CORRESPONDING #( it_mapping ).

    SELECT SINGLE * FROM z_i_ca_mapping AS _saved
        INNER JOIN @lv_comp AS _tobe_save ON _saved~boundaryapp = _tobe_save~boundaryapp
        AND _saved~businessobject = _tobe_save~businessobject
        AND _saved~propseqno = _tobe_save~propseqno INTO @DATA(lt_save_mappings).

    IF sy-subrc = 0.
      ASSIGN lt_save_mappings-_saved TO <fs_save_mapping>.
    ENDIF.

    LOOP AT it_mapping ASSIGNING FIELD-SYMBOL(<ls_mapping>).
      DO 5 TIMES.
        DATA(lv_idx) = sy-index.

        ASSIGN COMPONENT |%control-boundaryapp| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<ctrl_bapp>).
        ASSIGN COMPONENT |%control-boundaryappkey{ lv_idx }| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<ctrl_bkey>).
        ASSIGN COMPONENT |%control-boundaryappvalue{ lv_idx }| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<ctrl_bval>).
        ASSIGN COMPONENT |%control-sapkey{ lv_idx }| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<ctrl_skey>).
        ASSIGN COMPONENT |%control-sapvalue{ lv_idx }| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<ctrl_sval>).

        IF <ctrl_bapp> = if_abap_behv=>mk-on OR
           <ctrl_bkey> = if_abap_behv=>mk-on OR
           <ctrl_bval> = if_abap_behv=>mk-on OR
           <ctrl_skey> = if_abap_behv=>mk-on OR
           <ctrl_sval> = if_abap_behv=>mk-on.

          ASSIGN COMPONENT |boundaryapp| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<bapp>).
          ASSIGN COMPONENT |sapkey{ lv_idx }| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<skey>).
          ASSIGN COMPONENT |boundaryappkey{ lv_idx }| OF STRUCTURE <ls_mapping> TO FIELD-SYMBOL(<bkey>).

          IF  <fs_save_mapping> IS ASSIGNED.
            ASSIGN COMPONENT |boundaryapp| OF STRUCTURE <fs_save_mapping> TO FIELD-SYMBOL(<lf_saved_bapp>).
            ASSIGN COMPONENT |sapkey{ lv_idx }| OF STRUCTURE <fs_save_mapping> TO FIELD-SYMBOL(<lf_saved_skey>).
            ASSIGN COMPONENT |boundaryappkey{ lv_idx }| OF STRUCTURE <fs_save_mapping> TO FIELD-SYMBOL(<lf_saved_bkey>).
          ENDIF.

          ls_saved_bapp = <bapp>.
          ls_saved_skey = <skey>.
          ls_saved_bkey = <bkey>.

          IF <bapp> IS ASSIGNED AND <bapp> IS INITIAL AND <lf_saved_bapp> IS ASSIGNED AND <lf_saved_bapp> IS NOT INITIAL.
            ls_saved_bapp = <lf_saved_bapp>.
          ENDIF.

          IF <skey> IS ASSIGNED AND <skey> IS INITIAL AND <lf_saved_skey> IS ASSIGNED AND <lf_saved_skey> IS NOT INITIAL.
            ls_saved_skey = <lf_saved_skey>.
          ENDIF.

          IF  <bkey> IS ASSIGNED AND <bkey> IS INITIAL AND <lf_saved_bkey> IS ASSIGNED AND <lf_saved_bkey> IS NOT INITIAL.
            ls_saved_bkey = <lf_saved_bkey>.
          ENDIF.

          IF ls_saved_bapp IS NOT INITIAL AND ls_saved_skey IS NOT INITIAL AND ls_saved_bkey IS NOT INITIAL.
            APPEND VALUE #(
              fromsystem = 'S4'
              tosystem   = ls_saved_bapp
              fromagency = ls_saved_skey
              toagency   = ls_saved_bkey
              event_type = iv_event_type
            ) TO ct_event_payload.
          ENDIF.
        ENDIF.
      ENDDO.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
CLASS lhc_z_i_ca_mapping DEFINITION FINAL INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      validatetransportrequest FOR VALIDATE ON SAVE
        IMPORTING
          keys FOR mapping~validatetransportrequest,
      get_global_features FOR GLOBAL FEATURES
        IMPORTING
        REQUEST requested_features FOR mapping
        RESULT result,
      copymapping FOR MODIFY
        IMPORTING
          keys FOR ACTION mapping~copymapping,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR mapping
        RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING
                  keys   REQUEST requested_features FOR mapping
        RESULT    result.
ENDCLASS.

CLASS lhc_z_i_ca_mapping IMPLEMENTATION.
  METHOD validatetransportrequest.
    DATA change TYPE REQUEST FOR CHANGE z_i_ca_mapping_s.
    SELECT SINGLE transportrequestid
      FROM zca_mappingt_d_s
      WHERE singletonid = 1
      INTO @DATA(transportrequestid).
    lhc_rap_tdat_cts=>get( )->validate_changes(
                                transport_request = transportrequestid
                                table             = 'ZCA_MAPPINGTAB'
                                keys              = REF #( keys )
                                reported          = REF #( reported )
                                failed            = REF #( failed )
                                change            = REF #( change-mapping ) ).
  ENDMETHOD.
  METHOD get_global_features.
    DATA edit_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.
    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      edit_flag = if_abap_behv=>fc-o-enabled.
    ENDIF.
    result-%update = edit_flag.
    result-%delete = edit_flag.
  ENDMETHOD.
  METHOD copymapping.
    DATA new_mapping TYPE TABLE FOR CREATE z_i_ca_mapping_s\_mapping.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-mapping = VALUE #( FOR fkey IN keys ( %tky = fkey-%tky ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF z_i_ca_mapping_s IN LOCAL MODE
      ENTITY mapping
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(ref_mapping)
      FAILED DATA(read_failed).

    LOOP AT ref_mapping ASSIGNING FIELD-SYMBOL(<ref_mapping>).
      DATA(key) = keys[ KEY draft %tky = <ref_mapping>-%tky ].
      DATA(key_cid) = key-%cid.
      APPEND VALUE #(
        %tky-singletonid = 1
        %is_draft = <ref_mapping>-%is_draft
        %target = VALUE #( (
          %cid = key_cid
          %is_draft = <ref_mapping>-%is_draft
          %data = CORRESPONDING #( <ref_mapping> EXCEPT

            boundaryapp
            businessobject
            createdat
            createdby
            lastchangedat
            lastchangedby
            singletonid
        ) ) )
      ) TO new_mapping ASSIGNING FIELD-SYMBOL(<new_mapping>).
      <new_mapping>-%target[ 1 ]-boundaryapp = to_upper( key-%param-boundaryapp ).
      <new_mapping>-%target[ 1 ]-businessobject = to_upper( key-%param-businessobject ).
    ENDLOOP.

    MODIFY ENTITIES OF z_i_ca_mapping_s IN LOCAL MODE
      ENTITY mappings CREATE BY \_mapping
      FIELDS (
               boundaryapp
               businessobject
               boundaryappkey1
               boundaryappvalue1
               sapkey1
               sapvalue1
               boundaryappkey2
               boundaryappvalue2
               sapkey2
               sapvalue2
               boundaryappkey3
               boundaryappvalue3
               sapkey3
               sapvalue3
               boundaryappkey4
               boundaryappvalue4
               sapkey4
               sapvalue4
               boundaryappkey5
               boundaryappvalue5
               sapkey5
               sapvalue5
             ) WITH new_mapping
      MAPPED DATA(mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-mapping = mapped_create-mapping.
    INSERT LINES OF read_failed-mapping INTO TABLE failed-mapping.

    IF failed-mapping IS INITIAL.
      reported-mapping = VALUE #( FOR created IN mapped-mapping (
                                                 %cid = created-%cid
                                                 %action-copymapping = if_abap_behv=>mk-on
                                                 %msg = mbc_cp_api=>message( )->get_item_copied( )
                                                 %path-mappings-%is_draft = created-%is_draft
                                                 %path-mappings-singletonid = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_CA_MAPPING' ID 'ACTVT' FIELD '02'.
    DATA(is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%action-copymapping = is_authorized.
  ENDMETHOD.
  METHOD get_instance_features.
    result = VALUE #( FOR row IN keys ( %tky = row-%tky
                                        %action-copymapping = COND #( WHEN row-%is_draft = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_ca_mapping.
  PUBLIC SECTION.

    CLASS-METHODS on_sync_event
      IMPORTING it_sync_event TYPE zcl_bp_ca_mapping=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_sync_event.
    RAISE ENTITY EVENT z_i_ca_mapping_s~syncchanges FROM it_sync_event.
  ENDMETHOD.

ENDCLASS.
