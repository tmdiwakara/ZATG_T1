CLASS lcl_z_r_mda_prodcost DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_mda_prodcost IMPLEMENTATION.

  METHOD save_modified.
    DATA: lv_create_error_count TYPE int8,
          lv_create_pass_count  TYPE int8,
          lv_update_error_count TYPE int8,
          lv_update_pass_count  TYPE int8.

    IF create-prodcost IS NOT INITIAL.
      LOOP AT create-prodcost ASSIGNING FIELD-SYMBOL(<lf_create>).
        lv_create_pass_count += 1.
      ENDLOOP.
    ENDIF.

    IF update-prodcost IS NOT INITIAL.
      LOOP AT update-prodcost ASSIGNING FIELD-SYMBOL(<lf_update>).
        lv_update_pass_count += 1.
      ENDLOOP.

    ENDIF.

    DATA(lv_text_v1) = |CREATE_PASS={ lv_create_pass_count },|.
    DATA(lv_text_v2) = |CREATE_FAILED={ lv_create_error_count },|.
    DATA(lv_text_v3) = |UPDATE_PASS={ lv_update_pass_count },|.
    DATA(lv_text_v4) = |UPDATE_FAILED={ lv_update_error_count }|.

    APPEND VALUE #(
        %msg = new_message(
           id = 'ZATG_MDM'
           number = '008'
           severity = if_abap_behv_message=>severity-information
           v1 = lv_text_v1
           v2 = lv_text_v2
           v3 = lv_text_v3
           v4 = lv_text_v4 ) ) TO reported-prodcost.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_prodcost DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR prodcost RESULT result.
    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION prodcost~loadexcelcontent_prodcost.

ENDCLASS.

CLASS lhc_prodcost IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD loadexcelcontent.
    DATA: lt_create_records TYPE TABLE FOR CREATE z_r_mda_prodcost,
          lt_cost_master    TYPE STANDARD TABLE OF z_i_mda_prodcost WITH EMPTY KEY,
          lt_update_records TYPE TABLE FOR UPDATE z_r_mda_prodcost,
          lt_mapped         TYPE RESPONSE FOR MAPPED z_r_mda_prodcost,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_mda_prodcost,
          lt_repo           TYPE RESPONSE FOR REPORTED z_r_mda_prodcost.

    zcl_mda_prod_reg=>readexceldata(
      EXPORTING
        ricef_id         = keys[ 1 ]-%param-ricef_id
        file_id          = keys[ 1 ]-%param-file_id
        entity           = keys[ 1 ]-%param-entity
        ev_excel_cds = 'Z_R_MDA_PRODCOST_EXCEL'
      IMPORTING
        e_cost_master = lt_cost_master
    ).

    IF lt_cost_master IS  NOT INITIAL.
      SELECT *
        FROM @lt_cost_master AS ls_excel_data
        WHERE NOT EXISTS (
          SELECT 1
            FROM z_r_mda_prodcost AS ls_saved
            WHERE ls_saved~country = ls_excel_data~country
              AND ls_saved~costdetail    = ls_excel_data~costdetail
              AND ls_saved~category      = ls_excel_data~category
              AND ls_saved~notifyingbody  = ls_excel_data~notifyingbody
              AND ls_saved~costdriver  = ls_excel_data~costdriver
        )
        INTO TABLE @DATA(lt_create).

      IF sy-subrc = 0 AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_cost_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_cost_create> CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        MODIFY ENTITIES OF z_r_mda_prodcost IN LOCAL MODE
        ENTITY prodcost
        CREATE FROM lt_create_records
        MAPPED lt_mapped
        FAILED lt_failed
        REPORTED lt_repo.
      ENDIF.

* Update Exiting Records
      SELECT * FROM @lt_cost_master AS ls_excel_data
          INNER JOIN z_r_mda_prodcost AS ls_saved ON ls_excel_data~country = ls_saved~country
                                                  AND ls_excel_data~costdetail = ls_saved~costdetail
                                                  AND ls_excel_data~category = ls_saved~category
                                                  AND ls_excel_data~notifyingbody = ls_saved~notifyingbody
                                                  AND ls_excel_data~costdriver = ls_saved~costdriver
      INTO TABLE @DATA(lt_update).

      IF sy-subrc = 0 AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_cost_update>).
          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_cost_update>-ls_excel_data CHANGING CONTROL ).
        ENDLOOP.

        MODIFY ENTITIES OF z_r_mda_prodcost IN LOCAL MODE
        ENTITY prodcost
        UPDATE FROM lt_update_records
        MAPPED lt_mapped
        FAILED lt_failed
        REPORTED lt_repo.
      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
