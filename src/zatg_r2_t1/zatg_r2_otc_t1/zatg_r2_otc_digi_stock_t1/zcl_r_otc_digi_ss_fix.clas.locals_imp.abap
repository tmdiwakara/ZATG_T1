CLASS lsc_z_r_otc_digi_ss_fix DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_digi_ss_fix IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_z_r_otc_digi_ss_fix DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR fixedvalue RESULT result.

    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION fixedvalue~loadexcelcontent.

ENDCLASS.

CLASS lhc_z_r_otc_digi_ss_fix IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD loadexcelcontent.
    DATA: lt_excel_data     TYPE STANDARD TABLE OF z_r_otc_digi_ss_fix,
          lt_create_records TYPE TABLE FOR CREATE z_r_otc_digi_ss_fix,
          lt_update_records TYPE TABLE FOR UPDATE z_r_otc_digi_ss_fix,
          lt_reported       TYPE RESPONSE FOR REPORTED z_r_otc_digi_ss_fix,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_otc_digi_ss_fix,
          lt_mapped_info    TYPE RESPONSE FOR MAPPED  z_r_otc_digi_ss_fix.

    " calling the class to extract the excel data uploaded
    zcl_ca_extract_excel_data=>readexceldata( EXPORTING iv_ricef_id   = keys[ 1 ]-%param-ricef_id
                                                        iv_file_id    = keys[ 1 ]-%param-file_id
                                                        iv_table_type = 'Z_R_OTC_DIGI_SS_FIX'
                                              IMPORTING er_excel_data = DATA(lr_data)
                                                        es_excel_info = DATA(ls_excelinfo) ).

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lr_data->* TO <lf_t_temp_data>.

    lt_excel_data = CORRESPONDING #( <lf_t_temp_data> ).
    IF lt_excel_data IS NOT INITIAL.

      DATA(lt_temp) = lt_excel_data[].
      SORT lt_temp BY region digiplatform.
      DELETE ADJACENT DUPLICATES FROM lt_temp COMPARING region digiplatform.

      DATA(lv_count_temp) = lines( lt_temp ).
      DATA(lv_count_data) = lines( lt_excel_data ).

      IF lv_count_temp = lv_count_data.

      ELSEIF lv_count_temp < lv_count_data.
        DATA(lt_difference) = lt_excel_data[].
        CLEAR lt_difference.

        lt_difference = VALUE #(
                  FOR ls_entry IN lt_excel_data
              LET lv_valid = COND boolean_flg( WHEN NOT line_exists(
                                                lt_temp[ region       = ls_entry-region
                                                         digiplatform = ls_entry-digiplatform
                                                        ] )
                                               THEN abap_true
                                               ELSE abap_false )
              IN  ( LINES OF COND #( WHEN lv_valid = abap_true THEN VALUE #( ( ls_entry ) ) ) ) ).
        IF lt_difference IS NOT INITIAL.

          failed-fixedvalue = VALUE #( BASE failed-fixedvalue FOR ls_diff IN lt_difference
                                       ( %key-region       = ls_diff-region
                                         %key-digiplatform = ls_diff-digiplatform ) ).
          reported-fixedvalue = VALUE #( BASE reported-fixedvalue FOR ls_diff IN lt_difference
                                         ( %key-region       = ls_diff-region
                                           %key-digiplatform = ls_diff-digiplatform
                                                    %msg     = new_message(
                                                    id       = 'ZATG_OTC'
                                                    number   = '001'
                                                    severity = if_abap_behv_message=>severity-error
                                                    v1       = |/{ ls_diff-region }|
                                                    v2       = |/{ ls_diff-digiplatform }|
                                                               ) ) ).
        ENDIF.
      ENDIF.

*  getting the new record that is passed from the excel
      SELECT * FROM @lt_excel_data AS ls_excel_data
        WHERE NOT EXISTS (
          SELECT 1 FROM z_r_otc_digi_ss_fix AS ls_saved
            WHERE ls_saved~region = ls_excel_data~region
              AND ls_saved~digiplatform = ls_excel_data~digiplatform )
        INTO TABLE @DATA(lt_create).

      IF sy-subrc IS INITIAL AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_prod_group_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_prod_group_create> CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        IF lt_create_records IS NOT INITIAL.

          MODIFY ENTITIES OF z_r_otc_digi_ss_fix IN LOCAL MODE
                 ENTITY fixedvalue
                 CREATE FROM lt_create_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.

      " Getting the existing record to overwrite the value
      SELECT *
        FROM @lt_excel_data AS ls_excel_data
               INNER JOIN
                 z_r_otc_digi_ss_fix AS ls_saved ON
                 ls_saved~region = ls_excel_data~region
              AND ls_saved~digiplatform = ls_excel_data~digiplatform
        INTO TABLE @DATA(lt_update).

      IF sy-subrc IS INITIAL AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_prod_group_update>).
          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_prod_group_update>-ls_excel_data CHANGING CONTROL ).
        ENDLOOP.

        IF lt_update_records IS NOT INITIAL.
          MODIFY ENTITIES OF z_r_otc_digi_ss_fix IN LOCAL MODE
                 ENTITY fixedvalue
                 UPDATE FROM lt_update_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.
    ENDIF.

*    " deleting the entry from the staging table zca_file_upload
*    DATA(lv_ricef_id) = keys[ 1 ]-%param-ricef_id.
*    DATA(lv_file_id) = keys[ 1 ]-%param-file_id.
*
*    DELETE FROM zca_file_upload WHERE ricef_id = @lv_ricef_id AND file_id = @lv_file_id. "#EC CI_SUBRC

  ENDMETHOD.

ENDCLASS.
