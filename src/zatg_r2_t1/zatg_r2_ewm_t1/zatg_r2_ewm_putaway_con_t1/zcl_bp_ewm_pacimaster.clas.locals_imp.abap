CLASS lsc_z_r_ewm_pacimaster DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ewm_pacimaster IMPLEMENTATION.

  METHOD save_modified.
    DATA: lv_create_pass_count TYPE int8,
          lv_update_pass_count TYPE int8.

    IF create-pacimaster IS NOT INITIAL.
      LOOP AT create-pacimaster ASSIGNING FIELD-SYMBOL(<lf_create>).
        lv_create_pass_count += 1.
      ENDLOOP.
    ENDIF.

    IF update-pacimaster IS NOT INITIAL.
      LOOP AT update-pacimaster ASSIGNING FIELD-SYMBOL(<lf_update>).
        lv_update_pass_count += 1.
      ENDLOOP.
    ENDIF.

    DATA(lv_text_v1) = |CREATE_PASS={ lv_create_pass_count },|.
    DATA(lv_text_v2) = |UPDATE_PASS={ lv_update_pass_count },|.

    APPEND VALUE #(
        %msg = new_message(
           id = 'ZATG_EWM'
           number = '900'
           severity = if_abap_behv_message=>severity-information
           v1 = lv_text_v1
           v2 = lv_text_v2 ) ) TO reported-pacimaster.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_pacimaster DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR pacimaster RESULT result.
    METHODS load_excel_content FOR MODIFY
      IMPORTING keys FOR ACTION pacimaster~load_excel_content.

ENDCLASS.

CLASS lhc_pacimaster IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD load_excel_content.
    DATA: lv_file_info      TYPE z_r_ca_file_upload,
          lt_pacimaster     TYPE STANDARD TABLE OF z_r_ewm_pacimaster,
          lt_create_records TYPE TABLE FOR CREATE  z_r_ewm_pacimaster,
          lt_mapped         TYPE RESPONSE FOR MAPPED z_r_ewm_pacimaster,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_ewm_pacimaster,
          lt_reported       TYPE RESPONSE FOR REPORTED z_r_ewm_pacimaster,
          lt_update_records TYPE TABLE FOR UPDATE  z_r_ewm_pacimaster,
          lt_delete_keys    TYPE TABLE FOR DELETE z_c_ca_file_upload.

    lv_file_info = VALUE #( fileid = keys[ 1 ]-%param-file_id ricefid = keys[ 1 ]-%param-ricef_id ).
    zcl_ewm_pacimaster=>readexceldata(
      EXPORTING
        iv_file_info  = lv_file_info
  IMPORTING
    ev_pacimaster = lt_pacimaster
    ).

    IF lt_pacimaster IS NOT INITIAL.
      SELECT * FROM @lt_pacimaster AS ls_excel
      WHERE NOT EXISTS (
          SELECT 1
              FROM z_r_ewm_pacimaster AS ls_saved
              WHERE ( ls_saved~articlehierarchy = ls_excel~articlehierarchy
                    AND ls_saved~articlehierarchylevel = ls_excel~articlehierarchylevel
                    AND ls_saved~brand = ls_excel~brand
                    AND ls_saved~site = ls_excel~site ) )
              INTO TABLE @DATA(lt_create) .

      IF sy-subrc = 0 AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_create> CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        MODIFY  ENTITIES OF z_r_ewm_pacimaster IN LOCAL MODE
        ENTITY pacimaster
        CREATE FROM lt_create_records
        MAPPED lt_mapped
        FAILED lt_failed
        REPORTED lt_reported.
      ENDIF.

      "Update Exiting Records
      SELECT * FROM @lt_pacimaster AS ls_excel
      INNER JOIN z_r_ewm_pacimaster AS ls_saved ON ls_excel~articlehierarchy = ls_saved~articlehierarchy
                                                    AND ls_excel~articlehierarchylevel = ls_saved~articlehierarchylevel
                                                    AND ls_excel~brand = ls_saved~brand
                                                    AND ls_excel~site = ls_saved~site
                                                    INTO TABLE @DATA(lt_update).

      IF sy-subrc = 0 AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_update>).
          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_update>-ls_excel CHANGING CONTROL ).
        ENDLOOP.

        MODIFY ENTITIES OF z_r_ewm_pacimaster IN LOCAL MODE
        ENTITY pacimaster
        UPDATE FROM lt_update_records
        MAPPED lt_mapped
        FAILED lt_failed
        REPORTED lt_reported.
      ENDIF.
    ENDIF.

    "Delete File Record
    SELECT fileid, ricefid FROM z_c_ca_file_upload
    WHERE lastchangedby = @sy-uname AND ricefid = @zcl_bp_ewm_pacimaster=>gc_e0021_wricef
    AND lastchangedat < @sy-datum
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

ENDCLASS.
