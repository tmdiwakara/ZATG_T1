*&---------------------------------------------------------------------*
*& Enhancement OTC_E0031 - Behavior Implementation                     *
*&---------------------------------------------------------------------*
*& Title        :  Digital Threshold Quantity upload
*& Item Ref     :  OTC_E0031
*& Date         :  16/06/2025
*& Author       :  Rishabh Agarwal/TM6751
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*

CLASS lhc_z_r_otc_thrshld_qty DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR qty_update RESULT result.

    METHODS validatekey FOR VALIDATE ON SAVE
      IMPORTING keys FOR qty_update~validatekey.

    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION qty_update~loadexcelcontent.

ENDCLASS.

CLASS lhc_z_r_otc_thrshld_qty IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD validatekey.
    TYPES: ltt_otc_thrshld_qty TYPE STANDARD TABLE OF z_r_otc_thrshld_qty WITH KEY article site.
    READ ENTITIES OF z_r_otc_thrshld_qty IN LOCAL MODE
    ENTITY qty_update
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_data).

    IF lt_data IS NOT INITIAL.

      "Article validation
      DATA(lt_temp) = lt_data[].
      SORT lt_temp BY article.

      SELECT FROM i_productstdvh AS mara RIGHT OUTER JOIN @lt_temp AS data
      ON mara~productexternalid = data~article
      FIELDS mara~product AS article, data~article AS excelarticle, data~site AS excelsite, data~marketplacevendor AS excelvendor,
      data~thresholdqty AS thresholdqty
      INTO TABLE @DATA(lt_valid_article).
      IF lt_valid_article IS NOT INITIAL AND sy-subrc IS INITIAL.
        failed-qty_update = VALUE #( BASE failed-qty_update FOR ls_article IN lt_valid_article WHERE ( article IS INITIAL )
                                   (  %key-article = ls_article-excelarticle
                                      %key-site    = ls_article-excelsite ) ).
        reported-qty_update = VALUE #( BASE reported-qty_update FOR ls_article IN lt_valid_article WHERE ( article IS INITIAL )
                                      ( %key-article = ls_article-excelarticle
                                        %key-site    = ls_article-excelsite
                                        %msg = new_message(
                                             id       = 'ZATG_OTC'
                                             number   = '001'
                                             severity = if_abap_behv_message=>severity-error
                                             v3       = |/{ ls_article-excelvendor }|
                                             v1       = |/{ ls_article-excelarticle }|
                                             v2       = |/{ ls_article-excelsite }|
                                             v4       = |/{ ls_article-thresholdqty }|
                                           ) ) ).
      ENDIF.

      "Site validation
      CLEAR lt_temp.
      lt_temp = lt_data[].
      SORT lt_temp BY site.

      SELECT FROM i_plantstdvh AS t001w RIGHT OUTER JOIN @lt_temp AS data
      ON t001w~plant = data~site
      FIELDS t001w~plant AS site, data~article AS excelarticle, data~site AS excelsite, data~marketplacevendor AS excelvendor,
      data~thresholdqty AS thresholdqty
      INTO TABLE @DATA(lt_valid_site).
      IF lt_valid_site IS NOT INITIAL AND sy-subrc IS INITIAL.
        failed-qty_update = VALUE #( BASE failed-qty_update FOR ls_site IN lt_valid_site WHERE ( site IS INITIAL )
                                   (  %key-article = ls_site-excelarticle
                                    %key-site    = ls_site-excelsite ) ).
        reported-qty_update = VALUE #( BASE reported-qty_update FOR ls_site IN lt_valid_site WHERE ( site IS INITIAL )
                                      ( %key-article = ls_site-excelarticle
                                        %key-site    = ls_site-excelsite
                                        %msg = new_message(
                                             id       = 'ZATG_OTC'
                                             number   = '002'
                                             severity = if_abap_behv_message=>severity-error
                                             v3       = |/{ ls_site-excelvendor }|
                                             v1       = |/{ ls_site-excelarticle }|
                                             v2       = |/{ ls_site-excelsite }|
                                             v4       = |/{ ls_site-thresholdqty }|
                                           ) ) ).
      ENDIF.

      "Vendor validation
      CLEAR lt_temp.
      lt_temp = lt_data[].
      SORT lt_temp BY marketplacevendor.

      LOOP AT lt_temp ASSIGNING FIELD-SYMBOL(<lf_temp>) WHERE marketplacevendor IS NOT INITIAL .
        <lf_temp>-marketplacevendor = |{ <lf_temp>-marketplacevendor ALPHA = IN }|.
      ENDLOOP.

      DATA(lt_vendor_present) = lt_temp.
      DELETE lt_vendor_present WHERE marketplacevendor IS INITIAL.

      IF lt_vendor_present IS NOT INITIAL.

        SELECT FROM i_supplier AS lfa1 RIGHT OUTER JOIN @lt_temp AS data
        ON lfa1~supplier = data~marketplacevendor
        FIELDS lfa1~supplier AS vendor, data~article AS excelarticle, data~site AS excelsite, data~marketplacevendor AS excelvendor,
        data~thresholdqty AS thresholdqty
        WHERE data~marketplacevendor IS NOT INITIAL
        INTO TABLE @DATA(lt_valid_vendor).

        IF lt_valid_vendor IS NOT INITIAL AND sy-subrc IS INITIAL.
          failed-qty_update = VALUE #( BASE failed-qty_update FOR ls_vendor IN lt_valid_vendor WHERE ( vendor IS INITIAL )
                                     (  %key-article = ls_vendor-excelarticle
                                        %key-site    = ls_vendor-excelsite ) ).
          reported-qty_update = VALUE #( BASE reported-qty_update FOR ls_vendor IN lt_valid_vendor WHERE ( vendor IS INITIAL )
                                        ( %key-article = ls_vendor-excelarticle
                                          %key-site    = ls_vendor-excelsite
                                          %msg = new_message(
                                               id       = 'ZATG_OTC'
                                               number   = '003'
                                               severity = if_abap_behv_message=>severity-error
                                               v1       = |/{ ls_vendor-excelvendor ALPHA = OUT }|
                                               v2       = |/{ ls_vendor-excelarticle }|
                                               v3       = |/{ ls_vendor-excelsite }|
                                               v4       = |/{ ls_vendor-thresholdqty }|
                                             ) ) ).
        ENDIF.
      ENDIF.

    ENDIF.
  ENDMETHOD.

  METHOD loadexcelcontent.
    DATA lt_thrshold_qty_upd TYPE STANDARD TABLE OF z_r_otc_thrshld_qty.
    DATA lt_create_records   TYPE TABLE FOR CREATE z_r_otc_thrshld_qty.
    DATA lt_update_record    TYPE TABLE FOR UPDATE z_r_otc_thrshld_qty.
    DATA lt_mapped_info      TYPE RESPONSE FOR MAPPED z_r_otc_thrshld_qty.
    DATA lt_reported         TYPE RESPONSE FOR REPORTED z_r_otc_thrshld_qty.
    DATA lt_failed           TYPE RESPONSE FOR FAILED z_r_otc_thrshld_qty.
    DATA lv_cutoffdate       TYPE timestamp.

    " calling the class to extract the excel data uplaoded
    zcl_ca_extract_excel_data=>readexceldata( EXPORTING iv_ricef_id   = keys[ 1 ]-%param-ricef_id
                                                        iv_file_id    = keys[ 1 ]-%param-file_id
                                                        iv_table_type = 'Z_R_OTC_THRSHLD_QTY'
                                              IMPORTING er_excel_data = DATA(lr_data)
                                              " TODO: variable is assigned but never used (ABAP cleaner)
                                                        es_excel_info = DATA(ls_excelinfo) ).

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lr_data->* TO <lf_t_temp_data>.

    lt_thrshold_qty_upd = CORRESPONDING #( <lf_t_temp_data> ).

    IF lt_thrshold_qty_upd IS NOT INITIAL.

      " Duplicate check validation
      DATA(lt_temp) = lt_thrshold_qty_upd[].
      SORT lt_temp BY article
                      site
                      marketplacevendor.
      DELETE ADJACENT DUPLICATES FROM lt_temp COMPARING article site marketplacevendor.
      DATA(lv_count_temp) = lines( lt_temp ).
      DATA(lv_count_data) = lines( lt_thrshold_qty_upd ).

      IF lv_count_temp = lv_count_data.

      ELSEIF lv_count_temp < lv_count_data.
        DATA(lt_difference) = lt_thrshold_qty_upd[].
        CLEAR lt_difference.
        lt_difference = VALUE #(
                FOR ls_entry IN lt_thrshold_qty_upd
            LET lv_valid = COND boolean_flg( WHEN NOT line_exists(
                                                          lt_temp[ article           = ls_entry-article
                                                                   site              = ls_entry-site
                                                                   marketplacevendor = ls_entry-marketplacevendor
                                                                   thresholdqty      = ls_entry-thresholdqty ] )
                                             THEN abap_true
                                             ELSE abap_false )
            IN  ( LINES OF COND #( WHEN lv_valid = abap_true THEN VALUE #( ( ls_entry ) ) ) ) ).
        IF lt_difference IS NOT INITIAL.

          failed-qty_update = VALUE #( BASE failed-qty_update FOR ls_diff IN lt_difference
                                       ( %key-article = ls_diff-article
                                         %key-site    = ls_diff-site ) ).
          reported-qty_update = VALUE #( BASE reported-qty_update FOR ls_diff IN lt_difference
                                         ( %key-article = ls_diff-article
                                           %key-site    = ls_diff-site
                                           %msg         = new_message(
                                                              id       = 'ZATG_OTC'
                                                              number   = '005'
                                                              severity = if_abap_behv_message=>severity-error
                                                              v1       = |/{ ls_diff-marketplacevendor ALPHA = OUT }|
                                                              v2       = |/{ ls_diff-article }|
                                                              v3       = |/{ ls_diff-site }|
                                                              v4       = |/{ ls_diff-thresholdqty }| ) ) ).
        ENDIF.
      ENDIF.

*  getting the new record that is passed from the excel
      SELECT * FROM @lt_thrshold_qty_upd AS ls_excel_data
        WHERE NOT EXISTS (
          SELECT 1 FROM z_r_otc_thrshld_qty AS ls_saved
            WHERE ls_saved~article = ls_excel_data~article
              AND ls_saved~site    = ls_excel_data~site )
        INTO TABLE @DATA(lt_create).

      IF sy-subrc IS INITIAL AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_prod_group_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_prod_group_create> CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        IF lt_create_records IS NOT INITIAL.

          MODIFY ENTITIES OF z_r_otc_thrshld_qty IN LOCAL MODE
                 ENTITY qty_update
                 CREATE FROM lt_create_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.

      " Getting the existing record to overwrite the value
      SELECT *
        FROM @lt_thrshold_qty_upd AS ls_excel_data
               INNER JOIN
                 z_r_otc_thrshld_qty AS ls_saved ON  ls_excel_data~article = ls_saved~article
                                                 AND ls_excel_data~site    = ls_saved~site
        INTO TABLE @DATA(lt_update).

      IF sy-subrc IS INITIAL AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_prod_group_update>).
          APPEND INITIAL LINE TO lt_update_record ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_prod_group_update>-ls_excel_data CHANGING CONTROL ).
        ENDLOOP.

        IF lt_update_record IS NOT INITIAL.
          MODIFY ENTITIES OF z_r_otc_thrshld_qty IN LOCAL MODE
                 ENTITY qty_update
                 UPDATE FROM lt_update_record
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.
    ENDIF.

    " deleting the entry from the staging table zca_file_upload
    DATA(lv_ricef_id) = keys[ 1 ]-%param-ricef_id.
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA(lv_file_id) = keys[ 1 ]-%param-file_id.

    DELETE FROM zca_file_upload WHERE ricef_id = @lv_ricef_id. "#EC CI_SUBRC

    " Data cleansing from the custom table based on the lastchanged date ZOTC_THRSHLD_QTY
    DATA(lv_cleansing_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(lv_timezone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error INTO DATA(ls_error). " TODO: variable is assigned but never used (ABAP cleaner)
    ENDTRY.

    " Fetching the aging days to remove the entry where threshold quantity is 0
    SELECT SINGLE FROM z_i_ca_parameter
      FIELDS propertyval1
      WHERE ricefid    = @zcl_atg_otc_constants=>gc_otc_e0031_ricef
        AND actioncode = @zcl_atg_otc_constants=>gc_otc_e0031_action
        AND propname1  = @zcl_atg_otc_constants=>gc_otc_e0031_property
      INTO @DATA(lv_value).
    IF sy-subrc IS INITIAL.
      lv_cleansing_date -= CONV i( lv_value ).

      CONVERT DATE lv_cleansing_date TIME '235959' INTO TIME STAMP lv_cutoffdate TIME ZONE lv_timezone.
      DELETE FROM zotc_thrshld_qty                  "#EC CI_SUBRC
        WHERE threshold_qty  = '0'
          AND lastchangedon <= @lv_cutoffdate.
      IF sy-subrc IS INITIAL.
        CLEAR: lv_cutoffdate,
               lv_value.
      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
