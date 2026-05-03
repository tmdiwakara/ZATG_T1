CLASS lhc_rap_tdat_cts DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      get
        RETURNING
          VALUE(rt_result) TYPE REF TO if_mbc_cp_rap_tdat_cts.

ENDCLASS.

CLASS lhc_rap_tdat_cts IMPLEMENTATION.
  METHOD get.
    rt_result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_OTC_FAREYESHIPSTATUS'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'FareyeShippingStatu' table = 'ZOTCSHIPSTATUS' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS lhc_z_r_otc_fareyeshipstatus_s DEFINITION FINAL INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING
                  keys   REQUEST requested_features FOR fareyeshippingstall
        RESULT    result,
      selectcustomizingtransptreq FOR MODIFY
        IMPORTING
                  keys   FOR ACTION fareyeshippingstall~selectcustomizingtransptreq
        RESULT    result,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR fareyeshippingstall
        RESULT result.
ENDCLASS.

CLASS lhc_z_r_otc_fareyeshipstatus_s IMPLEMENTATION.
  METHOD get_instance_features.
    DATA: lv_selecttransport_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled,
          lv_edit_flag            TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    IF lhc_rap_tdat_cts=>get( )->is_editable( ) = abap_false.
      lv_edit_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    IF lhc_rap_tdat_cts=>get( )->is_transport_allowed( ) = abap_false.
      lv_selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    READ ENTITIES OF z_r_otc_fareyeshipstatus_s IN LOCAL MODE
    ENTITY fareyeshippingstall
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_all).
    IF lt_all[ 1 ]-%is_draft = if_abap_behv=>mk-off.
      lv_selecttransport_flag = if_abap_behv=>fc-o-disabled.
    ENDIF.
    result = VALUE #( (
               %tky = lt_all[ 1 ]-%tky
               %action-edit = lv_edit_flag
               %assoc-_fareyeshippingstatu = lv_edit_flag
               %action-selectcustomizingtransptreq = lv_selecttransport_flag ) ).
  ENDMETHOD.
  METHOD selectcustomizingtransptreq.
    MODIFY ENTITIES OF z_r_otc_fareyeshipstatus_s IN LOCAL MODE
      ENTITY fareyeshippingstall
        UPDATE FIELDS ( transportrequestid hidetransport )
        WITH VALUE #( FOR ls_key IN keys
                        ( %tky               = ls_key-%tky
                          transportrequestid = ls_key-%param-transportrequestid
                          hidetransport      = abap_false ) ).

    READ ENTITIES OF z_r_otc_fareyeshipstatus_s IN LOCAL MODE
      ENTITY fareyeshippingstall
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_entities).
    result = VALUE #( FOR ls_entity IN lt_entities
                        ( %tky   = ls_entity-%tky
                          %param = ls_entity ) ).
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_FAREYESHIPSTATUS' ID 'ACTVT' FIELD '02'.
    DATA(lv_is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%update      = lv_is_authorized.
    result-%action-edit = lv_is_authorized.
    result-%action-selectcustomizingtransptreq = lv_is_authorized.
  ENDMETHOD.
ENDCLASS.
CLASS lcl_z_r_otc_fareyeshipstatus_s DEFINITION FINAL INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS:
      save_modified REDEFINITION,
      cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lcl_z_r_otc_fareyeshipstatus_s IMPLEMENTATION.
  METHOD save_modified.
    READ TABLE update-fareyeshippingstall INDEX 1 INTO DATA(ls_all).
    IF ls_all-transportrequestid IS NOT INITIAL.
      lhc_rap_tdat_cts=>get( )->record_changes(
                                  transport_request = ls_all-transportrequestid
                                  create            = REF #( create )
                                  update            = REF #( update )
                                  delete            = REF #( delete ) )->update_last_changed_date_time( view_entity_name   = 'Z_I_OTC_FAREYESHIPSTATUS'
                                                                                                        maintenance_object = 'Z_BCM_OTC_FAREYESHIPSTATUS' ).
    ENDIF.
  ENDMETHOD.
  METHOD cleanup_finalize ##NEEDED.
  ENDMETHOD.
ENDCLASS.
CLASS lhc_z_i_otc_fareyeshipstatus DEFINITION FINAL INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      validatetransportrequest FOR VALIDATE ON SAVE
        IMPORTING
          keys FOR fareyeshippingstatu~validatetransportrequest,
      get_global_features FOR GLOBAL FEATURES
        IMPORTING
        REQUEST requested_features FOR fareyeshippingstatu
        RESULT result,
      copyfareyeshippingstatu FOR MODIFY
        IMPORTING
          keys FOR ACTION fareyeshippingstatu~copyfareyeshippingstatu,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR fareyeshippingstatu
        RESULT result,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING
                  keys   REQUEST requested_features FOR fareyeshippingstatu
        RESULT    result.
ENDCLASS.

CLASS lhc_z_i_otc_fareyeshipstatus IMPLEMENTATION.
  METHOD validatetransportrequest.
    DATA ls_change TYPE REQUEST FOR CHANGE z_r_otc_fareyeshipstatus_s.
    SELECT SINGLE transportrequestid
      FROM zotcshipstat_d_s
      WHERE singletonid = 1
      INTO @DATA(lv_transportrequestid).

    IF sy-subrc = 0. " + Add

      lhc_rap_tdat_cts=>get( )->validate_changes(
                                  transport_request = lv_transportrequestid
                                  table             = 'ZOTCSHIPSTATUS'
                                  keys              = REF #( keys )
                                  reported          = REF #( reported )
                                  failed            = REF #( failed )
                                  change            = REF #( ls_change-fareyeshippingstatu ) ).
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
  METHOD copyfareyeshippingstatu.
    DATA lv_new_fareyeshippingstatu TYPE TABLE FOR CREATE z_r_otc_fareyeshipstatus_s\_fareyeshippingstatu.

    IF lines( keys ) > 1.
      INSERT mbc_cp_api=>message( )->get_select_only_one_entry( ) INTO TABLE reported-%other.
      failed-fareyeshippingstatu = VALUE #( FOR ls_fkey IN keys ( %tky = ls_fkey-%tky ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF z_r_otc_fareyeshipstatus_s IN LOCAL MODE
      ENTITY fareyeshippingstatu
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_ref_fareyeshippingstatu)
      FAILED DATA(lt_read_failed).

    LOOP AT lt_ref_fareyeshippingstatu ASSIGNING FIELD-SYMBOL(<lf_ref_fareyeshippingstatu>).
      DATA(ls_key) = keys[ KEY draft %tky = <lf_ref_fareyeshippingstatu>-%tky ].
      DATA(lv_key_cid) = ls_key-%cid.
      APPEND VALUE #(
        %tky-singletonid = 1
        %is_draft = <lf_ref_fareyeshippingstatu>-%is_draft
        %target = VALUE #( (
          %cid = lv_key_cid
          %is_draft = <lf_ref_fareyeshippingstatu>-%is_draft
          %data = CORRESPONDING #( <lf_ref_fareyeshippingstatu> EXCEPT

            code
            singletonid
        ) ) )
      ) TO lv_new_fareyeshippingstatu ASSIGNING FIELD-SYMBOL(<lf_new_fareyeshippingstatu>).
      <lf_new_fareyeshippingstatu>-%target[ 1 ]-code = ls_key-%param-code.
    ENDLOOP.

    MODIFY ENTITIES OF z_r_otc_fareyeshipstatus_s IN LOCAL MODE
      ENTITY fareyeshippingstall CREATE BY \_fareyeshippingstatu
      FIELDS (
               code
               statusdescription
               priority
               finalupdate
               active
               createdby
               createdat
               lastchangedby
               lastchangedat
             ) WITH lv_new_fareyeshippingstatu
      MAPPED DATA(lt_mapped_create)
      FAILED failed
      REPORTED reported.

    mapped-fareyeshippingstatu = lt_mapped_create-fareyeshippingstatu.
    INSERT LINES OF lt_read_failed-fareyeshippingstatu INTO TABLE failed-fareyeshippingstatu.

    IF failed-fareyeshippingstatu IS INITIAL.
      reported-fareyeshippingstatu = VALUE #( FOR ls_created IN mapped-fareyeshippingstatu (
                                                 %cid = ls_created-%cid
                                                 %action-copyfareyeshippingstatu = if_abap_behv=>mk-on
                                                 %msg = mbc_cp_api=>message( )->get_item_copied( )
                                                 %path-fareyeshippingstall-%is_draft = ls_created-%is_draft
                                                 %path-fareyeshippingstall-singletonid = 1 ) ).
    ENDIF.
  ENDMETHOD.
  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'TABLE' FIELD 'Z_I_OTC_FAREYESHIPSTATUS' ID 'ACTVT' FIELD '02'.
    DATA(lv_is_authorized) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                                  ELSE if_abap_behv=>auth-unauthorized ).
    result-%action-copyfareyeshippingstatu = lv_is_authorized.
  ENDMETHOD.
  METHOD get_instance_features.
    result = VALUE #( FOR lv_row IN keys ( %tky = lv_row-%tky
                                        %action-copyfareyeshippingstatu = COND #( WHEN lv_row-%is_draft = if_abap_behv=>mk-off THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
   ) ).
  ENDMETHOD.
ENDCLASS.
