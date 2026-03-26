*&-------------------------------------------------------------------------------*
*& Enhancement: Cross Application Parameter           ---------------------------*
*&-------------------------------------------------------------------------------*
*& Title        :  Cross Application Parameter
*& Item Ref     :  CA
*& Date         :  30-May-2025
*& Author       :  Thushara Samaradiwakara / TM6389
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 05-Feb-2025  TM6389        DS4K903547    DEV:ABAP-V002-Utility Objects R1 ----*
*&-------------------------------------------------------------------------------*

CLASS lhc_rap_tdat_cts DEFINITION FINAL.
  PUBLIC SECTION.
    CLASS-METHODS:
      get
        RETURNING
          VALUE(result) TYPE REF TO if_mbc_cp_rap_tdat_cts.

ENDCLASS.

CLASS lhc_rap_tdat_cts IMPLEMENTATION.
  METHOD get.
    result = mbc_cp_api=>rap_tdat_cts( tdat_name = 'Z_BCM_CA_PARAMETER'
                                       table_entity_relations = VALUE #(
                                         ( entity = 'ParameterTable' table = 'ZCA_PARAMETER' )
                                       ) ) ##NO_TEXT.
  ENDMETHOD.
ENDCLASS.
CLASS lsc_z_r_ca_parameter DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ca_parameter IMPLEMENTATION.

  METHOD save_modified.
    DATA: lv_create_pass_count TYPE int8,
          lv_update_pass_count TYPE int8,
          lv_tr_result         TYPE REF TO if_mbc_cp_recording_result.

    IF create-parametertable IS NOT INITIAL.
      LOOP AT create-parametertable ASSIGNING FIELD-SYMBOL(<lf_create>).
        lv_create_pass_count += 1.
      ENDLOOP.
    ENDIF.

    IF update-parametertable IS NOT INITIAL.
      LOOP AT update-parametertable ASSIGNING FIELD-SYMBOL(<lf_update>).
        lv_update_pass_count += 1.

        "Update TR
        IF <lf_update>-transportrequestid IS NOT INITIAL.
          lhc_rap_tdat_cts=>get( )->record_changes(
            EXPORTING
              transport_request = <lf_update>-transportrequestid
              create            = REF #( create )
              update            = REF #( update )
              delete            = REF #( delete ) ).
        ENDIF.

      ENDLOOP.
    ENDIF.

    DATA(lv_text_v1) = |CREATE_PASS={ lv_create_pass_count },|.
    DATA(lv_text_v2) = |UPDATE_PASS={ lv_update_pass_count },|.

    APPEND VALUE #(
        %msg = new_message(
           id = 'ZATG_CA'
           number = '000'
           severity = if_abap_behv_message=>severity-information
           v1 = lv_text_v1
           v2 = lv_text_v2 ) ) TO reported-parametertable.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_param DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR parametertable RESULT result.
    METHODS load_excel_content FOR MODIFY
      IMPORTING keys FOR ACTION parametertable~load_excel_content.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR parametertable RESULT result.

    METHODS assign_customizing_transpt FOR MODIFY
      IMPORTING keys FOR ACTION parametertable~assign_customizing_transpt RESULT result.
ENDCLASS.

CLASS lhc_param IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD load_excel_content.
    DATA: lv_file_info      TYPE z_r_ca_file_upload,
          lt_caparameter    TYPE STANDARD TABLE OF z_r_ca_parameter WITH EMPTY KEY,
          lt_create_records TYPE TABLE FOR CREATE  z_r_ca_parameter,
          lt_mapped         TYPE RESPONSE FOR MAPPED z_r_ca_parameter,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_ca_parameter,
          lt_reported       TYPE RESPONSE FOR REPORTED z_r_ca_parameter,
          lt_update_records TYPE TABLE FOR UPDATE  z_r_ca_parameter,
          lt_delete_keys    TYPE TABLE FOR DELETE z_c_ca_file_upload.

    lv_file_info = VALUE #( fileid = keys[ 1 ]-%param-file_id ricefid = keys[ 1 ]-%param-ricef_id ).
    DATA(lv_transport_id) = keys[ 1 ]-%param-transportrequestid.

    zcl_ca_parameter=>readexceldata(
      EXPORTING
        iv_file_info  = lv_file_info
  IMPORTING
    ev_caparameter = lt_caparameter
    ).

    IF lt_caparameter IS NOT INITIAL.
      SELECT * FROM @lt_caparameter AS ls_excel
      WHERE NOT EXISTS (
          SELECT 1
              FROM z_r_ca_parameter AS ls_saved
              WHERE ( ls_saved~ricefid = ls_excel~ricefid
                    AND ls_saved~actioncode = ls_excel~actioncode
                    AND ls_saved~propseq = ls_excel~propseq ) )
              INTO TABLE @DATA(lt_create) .

      IF sy-subrc = 0 AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_create> CHANGING CONTROL ).
          <lf_create_record>-transportrequestid = lv_transport_id.
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        MODIFY  ENTITIES OF z_r_ca_parameter IN LOCAL MODE
        ENTITY parametertable
        CREATE FROM lt_create_records
        MAPPED lt_mapped
        FAILED lt_failed
        REPORTED lt_reported.
      ENDIF.

      "Update Exiting Records
      SELECT * FROM @lt_caparameter AS ls_excel
      INNER JOIN z_r_ca_parameter AS ls_saved ON ls_excel~ricefid = ls_saved~ricefid
                                                    AND ls_excel~actioncode = ls_saved~actioncode
                                                    AND ls_excel~propseq = ls_saved~propseq
                                                    INTO TABLE @DATA(lt_update).

      IF sy-subrc = 0 AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_update>).
          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_update>-ls_excel CHANGING CONTROL ).
          <lf_update_record>-transportrequestid = lv_transport_id.
        ENDLOOP.

        MODIFY ENTITIES OF z_r_ca_parameter IN LOCAL MODE
        ENTITY parametertable
        UPDATE FROM lt_update_records
        MAPPED lt_mapped
        FAILED lt_failed
        REPORTED lt_reported.
      ENDIF.
    ENDIF.

    "Delete File Record
    DATA(lv_sy_date) = cl_abap_context_info=>get_system_date( ).

    SELECT fileid, ricefid FROM z_r_ca_file_upload
    WHERE lastchangedby = @sy-uname AND ricefid = @zcl_bp_ca_parameter=>gc_caparam_wricef
    AND lastchangeddate < @lv_sy_date
    INTO TABLE @DATA(lt_del_attachment).

    IF sy-subrc = 0 AND lt_del_attachment IS NOT INITIAL.
      lt_delete_keys = VALUE #( FOR lv_delete IN lt_del_attachment ( fileid = lv_delete-fileid ricefid = lv_delete-ricefid ) ).

      MODIFY ENTITIES OF z_c_ca_file_upload
      ENTITY file
      DELETE FROM lt_delete_keys
      FAILED DATA(lt_del_failed)
      REPORTED DATA(lt_del_repo).
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD assign_customizing_transpt.
    MODIFY ENTITIES OF z_r_ca_parameter IN LOCAL MODE
    ENTITY parametertable
    UPDATE FIELDS ( transportrequestid hidetransport )
    WITH VALUE #( FOR key IN keys
                      (   %tky = key-%tky
                          transportrequestid = key-%param-transportrequestid
                          hidetransport = abap_false ) ).

    READ ENTITIES OF z_r_ca_parameter IN LOCAL MODE
    ENTITY parametertable
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    result = VALUE #( FOR entity IN entities
                                    (   %tky = entity-%tky
                                        %param = entity ) ).
  ENDMETHOD.
ENDCLASS.
