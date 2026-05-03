CLASS lhc_sites DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR sites RESULT result.

    METHODS validatesite FOR VALIDATE ON SAVE
      IMPORTING keys FOR sites~validatesite.
    METHODS validatewebsite FOR VALIDATE ON SAVE
      IMPORTING keys FOR sites~validatewebsite.
    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION sites~loadexcelcontent.

ENDCLASS.

CLASS lhc_sites IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD validatesite.
    READ ENTITIES OF z_r_otc_digi_psites IN LOCAL MODE
    ENTITY sites
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result).


    IF sy-subrc EQ 0 AND lt_result IS NOT INITIAL.
      "digital trading location validation
      DATA(lt_temp) = lt_result[].
      SELECT FROM i_plantstdvh AS t001w RIGHT OUTER JOIN @lt_temp AS data
        ON t001w~plant = data~digitaltradingloc
        FIELDS t001w~plant AS site, data~website AS website, data~digitaltradingloc AS exceldigisite, data~physicalstockloc AS excelphysite
        INTO TABLE @DATA(lt_valid_site).
      IF lt_valid_site IS NOT INITIAL AND sy-subrc IS INITIAL.
        failed-sites = VALUE #( BASE failed-sites FOR ls_site IN lt_valid_site WHERE ( site IS INITIAL )
                                   (  %key-website = ls_site-website
                                      %key-digitaltradingloc    = ls_site-exceldigisite
                                      %key-physicalstockloc     = ls_site-excelphysite ) ).
        reported-sites = VALUE #( BASE reported-sites FOR ls_site IN lt_valid_site WHERE ( site IS INITIAL )
                                      ( %key-website = ls_site-website
                                        %key-digitaltradingloc    = ls_site-exceldigisite
                                        %key-physicalstockloc     = ls_site-excelphysite
                                        %msg = new_message(
                                             id       = 'ZATG_OTC'
                                             number   = '007'
                                             severity = if_abap_behv_message=>severity-error
                                             v3       = |/{ ls_site-excelphysite ALPHA = OUT }|
                                             v2       = |/{ ls_site-exceldigisite }|
                                             v1       = |/{ ls_site-website }|
                                           ) ) ).
      ENDIF.

      "Physical stock location validation
      CLEAR lt_temp.
      lt_temp = lt_result[].
      SELECT FROM i_plantstdvh AS t001w RIGHT OUTER JOIN @lt_temp AS data
        ON t001w~plant = data~physicalstockloc
        FIELDS t001w~plant AS site, data~website AS website, data~digitaltradingloc AS exceldigisite, data~physicalstockloc AS excelphysite
        INTO TABLE @DATA(lt_valid_psite).
      IF lt_valid_psite IS NOT INITIAL AND sy-subrc IS INITIAL.
        failed-sites = VALUE #( BASE failed-sites FOR ls_psite IN lt_valid_psite WHERE ( site IS INITIAL )
                                   (  %key-website = ls_psite-website
                                      %key-digitaltradingloc    = ls_psite-exceldigisite
                                      %key-physicalstockloc     = ls_psite-excelphysite ) ).
        reported-sites = VALUE #( BASE reported-sites FOR ls_psite IN lt_valid_psite WHERE ( site IS INITIAL )
                                      ( %key-website = ls_psite-website
                                        %key-digitaltradingloc    = ls_psite-exceldigisite
                                        %key-physicalstockloc     = ls_psite-excelphysite
                                        %msg = new_message(
                                             id       = 'ZATG_OTC'
                                             number   = '008'
                                             severity = if_abap_behv_message=>severity-error
                                             v3       = |/{ ls_psite-excelphysite ALPHA = OUT }|
                                             v2       = |/{ ls_psite-exceldigisite }|
                                             v1       = |/{ ls_psite-website }|
                                           ) ) ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD validatewebsite.
    READ ENTITIES OF z_r_otc_digi_psites IN LOCAL MODE
      ENTITY sites
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    IF sy-subrc EQ 0 AND lt_result IS NOT INITIAL.
      SELECT FROM z_i_ca_parameter
             FIELDS actioncode, propname1, propertyval1
             WHERE ricefid    = @zcl_atg_otc_constants=>gc_otc_e0030_ricef
             AND actioncode = 'DIGITAL_PLATFORM'
             AND propname1  = 'WEBSITE'
             INTO TABLE @DATA(lt_param).
      IF lt_param IS NOT INITIAL.
        SELECT FROM z_r_otc_digi_ss_fix
        FIELDS region
        INTO TABLE @DATA(lt_region).
        IF sy-subrc IS INITIAL.
          SORT lt_region BY region.
          DELETE ADJACENT DUPLICATES FROM lt_region COMPARING region.
          DATA(lt_valid_websites) = REDUCE string_table(
                INIT combinations = VALUE string_table( )
                                    FOR ls_param IN lt_param
                                    FOR ls_region IN lt_region
                                    NEXT combinations = VALUE #( BASE combinations
                                    ( to_upper( |{ ls_param-propertyval1 }-{ ls_region-region }| ) ) ) ).
        ENDIF.

        "Validate user input
        DATA(lt_invalid_entries) = lt_result.
        CLEAR lt_invalid_entries.
        LOOP AT lt_result ASSIGNING FIELD-SYMBOL(<lf_result>).
          READ TABLE lt_valid_websites TRANSPORTING NO FIELDS
            WITH KEY table_line = to_upper( <lf_result>-website ).
          IF sy-subrc <> 0.
            APPEND <lf_result> TO lt_invalid_entries.
          ENDIF.
        ENDLOOP.

        IF lt_invalid_entries IS NOT INITIAL.
          failed-sites = VALUE #( BASE failed-sites FOR ls_site IN lt_invalid_entries
                                     (  %key-website = ls_site-website
                                        %key-digitaltradingloc    = ls_site-digitaltradingloc
                                        %key-physicalstockloc     = ls_site-physicalstockloc ) ).
          reported-sites = VALUE #( BASE reported-sites FOR ls_site IN lt_invalid_entries
                                        ( %key-website = ls_site-website
                                          %key-digitaltradingloc    = ls_site-digitaltradingloc
                                          %key-physicalstockloc     = ls_site-physicalstockloc
                                          %msg = new_message(
                                               id       = 'ZATG_OTC'
                                               number   = '021'
                                               severity = if_abap_behv_message=>severity-error
                                               v3       = |/{ ls_site-physicalstockloc ALPHA = OUT }|
                                               v2       = |/{ ls_site-digitaltradingloc }|
                                               v1       = |/{ ls_site-website }|
                                             ) ) ).
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD loadexcelcontent.

    DATA: lt_physical_site  TYPE STANDARD TABLE OF z_r_otc_digi_psites,
          lt_create_records TYPE TABLE FOR CREATE z_r_otc_digi_psites,
          lt_update_records TYPE TABLE FOR UPDATE z_r_otc_digi_psites,
          lt_reported       TYPE RESPONSE FOR REPORTED z_r_otc_digi_psites,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_otc_digi_psites,
          lt_mapped_info    TYPE RESPONSE FOR MAPPED  z_r_otc_digi_psites.

    " calling the class to extract the excel data uploaded
    zcl_ca_extract_excel_data=>readexceldata( EXPORTING iv_ricef_id   = keys[ 1 ]-%param-ricef_id
                                                        iv_file_id    = keys[ 1 ]-%param-file_id
                                                        iv_table_type = 'Z_R_OTC_DIGI_PSITES'
                                              IMPORTING er_excel_data = DATA(lr_data)
                                                        es_excel_info = DATA(ls_excelinfo) ).

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lr_data->* TO <lf_t_temp_data>.

    lt_physical_site = CORRESPONDING #( <lf_t_temp_data> ).

    IF lt_physical_site IS NOT INITIAL.
      " Duplicate check validation
      DATA(lt_temp) = lt_physical_site[].
      SORT lt_temp BY website digitaltradingloc physicalstockloc.
      DELETE ADJACENT DUPLICATES FROM lt_temp COMPARING website digitaltradingloc physicalstockloc.

      DATA(lv_count_temp) = lines( lt_temp ).
      DATA(lv_count_data) = lines( lt_physical_site ).

      IF lv_count_temp = lv_count_data.

      ELSEIF lv_count_temp < lv_count_data.
        DATA(lt_difference) = lt_physical_site[].
        CLEAR lt_difference.

        lt_difference = VALUE #(
                  FOR ls_entry IN lt_physical_site
              LET lv_valid = COND boolean_flg( WHEN NOT line_exists(
                                                            lt_temp[ website           = ls_entry-website
                                                                     digitaltradingloc = ls_entry-digitaltradingloc
                                                                     physicalstockloc  = ls_entry-physicalstockloc
                                                                    ] )
                                               THEN abap_true
                                               ELSE abap_false )
              IN  ( LINES OF COND #( WHEN lv_valid = abap_true THEN VALUE #( ( ls_entry ) ) ) ) ).
        IF lt_difference IS NOT INITIAL.

          failed-sites = VALUE #( BASE failed-sites FOR ls_diff IN lt_difference
                                       ( %key-website           = ls_diff-website
                                         %key-digitaltradingloc = ls_diff-digitaltradingloc
                                         %key-physicalstockloc  = ls_diff-physicalstockloc ) ).
          reported-sites = VALUE #( BASE reported-sites FOR ls_diff IN lt_difference
                                         ( %key-website           = ls_diff-website
                                           %key-digitaltradingloc = ls_diff-digitaltradingloc
                                           %key-physicalstockloc  = ls_diff-physicalstockloc
                                                              %msg     = new_message(
                                                              id       = 'ZATG_OTC'
                                                              number   = '005'
                                                              severity = if_abap_behv_message=>severity-error
                                                              v3       = |/{ ls_diff-physicalstockloc ALPHA = OUT }|
                                                              v2       = |/{ ls_diff-digitaltradingloc }|
                                                              v1       = |/{ ls_diff-website }|
                                                               ) ) ).
        ENDIF.
      ENDIF.

*  getting the new record that is passed from the excel
      SELECT * FROM @lt_physical_site AS ls_excel_data
        WHERE NOT EXISTS (
          SELECT 1 FROM z_r_otc_digi_psites AS ls_saved
            WHERE ls_saved~website = ls_excel_data~website
              AND ls_saved~digitaltradingloc    = ls_excel_data~digitaltradingloc
              AND ls_saved~physicalstockloc  = ls_excel_data~physicalstockloc )
        INTO TABLE @DATA(lt_create).

      IF sy-subrc IS INITIAL AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_prod_group_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_prod_group_create> CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        IF lt_create_records IS NOT INITIAL.

          MODIFY ENTITIES OF z_r_otc_digi_psites IN LOCAL MODE
                 ENTITY sites
                 CREATE FROM lt_create_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.
      " Getting the existing record to overwrite the value
      SELECT *
        FROM @lt_physical_site AS ls_excel_data
               INNER JOIN
                 z_r_otc_digi_psites AS ls_saved ON  ls_excel_data~website = ls_saved~website
                                                 AND ls_saved~digitaltradingloc    = ls_excel_data~digitaltradingloc
                                                 AND ls_saved~physicalstockloc  = ls_excel_data~physicalstockloc
        INTO TABLE @DATA(lt_update).

      IF sy-subrc IS INITIAL AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_prod_group_update>).
          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_prod_group_update>-ls_excel_data CHANGING CONTROL ).
        ENDLOOP.

        IF lt_update_records IS NOT INITIAL.
          MODIFY ENTITIES OF z_r_otc_digi_psites IN LOCAL MODE
                 ENTITY sites
                 UPDATE FROM lt_update_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.
    ENDIF.

    " deleting the entry from the staging table zca_file_upload
    DATA(lv_ricef_id) = keys[ 1 ]-%param-ricef_id.
    DATA(lv_file_id) = keys[ 1 ]-%param-file_id.

    DELETE FROM zca_file_upload WHERE ricef_id = @lv_ricef_id AND file_id = @lv_file_id. "#EC CI_SUBRC

  ENDMETHOD.

ENDCLASS.
