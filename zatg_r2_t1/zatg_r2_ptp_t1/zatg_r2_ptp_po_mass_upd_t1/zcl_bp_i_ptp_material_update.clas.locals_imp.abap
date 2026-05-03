CLASS lhc_materialupdate DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR materialupdate RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ materialupdate RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK materialupdate.

    " Download actions (4)
    METHODS downloadglobal FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~downloadglobal RESULT result.

    METHODS downloadsitewise FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~downloadsitewise RESULT result.

    METHODS downloadchar FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~downloadchar RESULT result.

    METHODS downloadpos FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~downloadpos RESULT result.

    " Upload actions (4)
    METHODS processglobal FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~processglobal RESULT result.

    METHODS processsitewise FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~processsitewise RESULT result.

    METHODS processchar FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~processchar RESULT result.

    METHODS processpos FOR MODIFY
      IMPORTING keys FOR ACTION materialupdate~processpos RESULT result.

ENDCLASS.

CLASS lhc_materialupdate IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  "**********************************************************************
  " DOWNLOAD ACTIONS (4) - Generate Excel templates
  "**********************************************************************

  METHOD downloadglobal.
    READ TABLE keys INDEX 1 INTO DATA(ls_key).

    DATA: lv_filename  TYPE string.

    lv_filename = |Global_Material_Update_Template.xlsx|.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result,
              lt_data    TYPE STANDARD TABLE OF z_a_ptp_global_mat_excel.

        " Define 9 column headers for Global Material Update
        APPEND VALUE #( column = 1 header = 'Variant Material' ) TO lt_headers.
        APPEND VALUE #( column = 2 header = 'C/R of Origin' ) TO lt_headers.
        APPEND VALUE #( column = 3 header = 'Material Description' ) TO lt_headers.
        APPEND VALUE #( column = 4 header = 'Long text- EN' ) TO lt_headers.
        APPEND VALUE #( column = 5 header = 'Long text- AR' ) TO lt_headers.
        APPEND VALUE #( column = 6 header = 'Brand' ) TO lt_headers.
        APPEND VALUE #( column = 7 header = 'Material Status - MARA Based' ) TO lt_headers.
        APPEND VALUE #( column = 8 header = 'ZSUPPLIERGLOBALSKU' ) TO lt_headers.
        APPEND VALUE #( column = 9 header = 'EAN' ) TO lt_headers.

        " Generate Excel
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_data
          it_headers    = lt_headers
          iv_sheet_name = 'Global Material Update' ).

        " Return result with %cid_ref
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = ls_excel-filename
          %param-file_content = ls_excel-filecontent
          %param-mime_type    = ls_excel-mimetype
          %param-message_type = 'S'
          %param-message      = 'Template downloaded successfully'
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = |Error|
          %param-message_type = 'E'
          %param-message      = lx_error->get_text( )
        ) TO result.
    ENDTRY.
  ENDMETHOD.

  METHOD downloadsitewise.
    READ TABLE keys INDEX 1 INTO DATA(ls_key).

    DATA: lv_filename  TYPE string.

    lv_filename = |SiteWise_Material_Update_Template.xlsx|.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result,
              lt_data    TYPE STANDARD TABLE OF z_a_ptp_sitewise_mat_excel.

        " Define 5 column headers for SiteWise Material Update
        APPEND VALUE #( column = 1 header = 'Variant Material' ) TO lt_headers.
        APPEND VALUE #( column = 2 header = 'Site/Plant' ) TO lt_headers.
        APPEND VALUE #( column = 3 header = 'MRP controller' ) TO lt_headers.
        APPEND VALUE #( column = 4 header = 'Country Code' ) TO lt_headers.
        APPEND VALUE #( column = 5 header = 'Rounding Profile' ) TO lt_headers.

        " Generate Excel
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_data
          it_headers    = lt_headers
          iv_sheet_name = 'SiteWise Material Update' ).

        " Return result with %cid_ref
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = ls_excel-filename
          %param-file_content = ls_excel-filecontent
          %param-mime_type    = ls_excel-mimetype
          %param-message_type = 'S'
          %param-message      = 'Template downloaded successfully'
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = |Error|
          %param-message_type = 'E'
          %param-message      = lx_error->get_text( )
        ) TO result.
    ENDTRY.
  ENDMETHOD.

  METHOD downloadchar.
    READ TABLE keys INDEX 1 INTO DATA(ls_key).

    DATA: lv_filename  TYPE string.

    lv_filename = |Characteristics_Update_Template.xlsx|.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result,
              lt_data    TYPE STANDARD TABLE OF z_a_ptp_char_mat_excel.

        " Define 4 column headers for Characteristics Update
        APPEND VALUE #( column = 1 header = 'Size' ) TO lt_headers.
        APPEND VALUE #( column = 2 header = 'Size Description' ) TO lt_headers.
        APPEND VALUE #( column = 3 header = 'Color' ) TO lt_headers.
        APPEND VALUE #( column = 4 header = 'Color Description' ) TO lt_headers.

        " Generate Excel
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_data
          it_headers    = lt_headers
          iv_sheet_name = 'Characteristics Update' ).

        " Return result with %cid_ref
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = ls_excel-filename
          %param-file_content = ls_excel-filecontent
          %param-mime_type    = ls_excel-mimetype
          %param-message_type = 'S'
          %param-message      = 'Template downloaded successfully'
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = |Error|
          %param-message_type = 'E'
          %param-message      = lx_error->get_text( )
        ) TO result.
    ENDTRY.
  ENDMETHOD.

  METHOD downloadpos.
    READ TABLE keys INDEX 1 INTO DATA(ls_key).

    DATA: lv_filename  TYPE string.

    lv_filename = |POS_Material_Update_Template.xlsx|.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result,
              lt_data    TYPE STANDARD TABLE OF z_a_ptp_pos_mat_excel.

        " Define 6 column headers for POS Material Update
        APPEND VALUE #( column = 1 header = 'Material' ) TO lt_headers.
        APPEND VALUE #( column = 2 header = 'Sales Organization' ) TO lt_headers.
        APPEND VALUE #( column = 3 header = 'Distribution Channel' ) TO lt_headers.
        APPEND VALUE #( column = 4 header = 'Plant' ) TO lt_headers.
        APPEND VALUE #( column = 5 header = 'Date (DATAE)' ) TO lt_headers.
        APPEND VALUE #( column = 6 header = 'Rebate Allowed (RBZUL)' ) TO lt_headers.

        " Generate Excel
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_data
          it_headers    = lt_headers
          iv_sheet_name = 'POS Material Update' ).

        " Return result with %cid_ref
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = ls_excel-filename
          %param-file_content = ls_excel-filecontent
          %param-mime_type    = ls_excel-mimetype
          %param-message_type = 'S'
          %param-message      = 'Template downloaded successfully'
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        APPEND VALUE #(
          %tky                    = ls_key-%tky
          %param-file_name    = |Error|
          %param-message_type = 'E'
          %param-message      = lx_error->get_text( )
        ) TO result.
    ENDTRY.
  ENDMETHOD.

  "**********************************************************************
  " UPLOAD ACTIONS (4) - Process Excel uploads
  "**********************************************************************

  METHOD processglobal.
    DATA: lt_excel_data  TYPE STANDARD TABLE OF z_a_ptp_global_mat_excel,
          lt_results     TYPE STANDARD TABLE OF z_a_ptp_mat_result,
          lt_mdm_input   TYPE STANDARD TABLE OF zptpglobalmatinput_s,
          lt_mdm_output  TYPE STANDARD TABLE OF zptpglobalmatresult_s,
          lv_file_id     TYPE sysuuid_x16,
          lv_test_run    TYPE abap_boolean,
          lr_excel_data  TYPE REF TO data,
          lv_row_counter TYPE int4 VALUE 0,
          lo_mdm_handler TYPE REF TO zcl_ptp_mdm_handler.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    " Read action parameters
    READ TABLE keys INDEX 1 INTO DATA(ls_key).
    CHECK sy-subrc = 0.

    lv_file_id = ls_key-%param-file_id.
    lv_test_run = ls_key-%param-is_test_run.

    "**********************************************************************
    " PHASE 1: EXTRACT EXCEL DATA
    "**********************************************************************
    TRY.
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = 'PTP-E0002'
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_GLOBAL_MAT_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_extract).
        APPEND VALUE #(
          row_number   = 0
          material     = ''
          status       = 'E'
          message_type = 'E'
          message      = |Excel extraction failed: { lx_extract->get_text( ) }|
        ) TO lt_results.

        result = VALUE #( FOR ls_res IN lt_results (
          %tky   = ls_key-%tky
          %param = ls_res
        ) ).
        RETURN.
    ENDTRY.

    "**********************************************************************
    " PHASE 2: VALIDATE DATA
    "**********************************************************************
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
      lv_row_counter = lv_row_counter + 1.

      " Skip completely empty rows
      IF <fs_excel>-variant_material IS INITIAL AND
         <fs_excel>-country_of_origin IS INITIAL AND
         <fs_excel>-material_description IS INITIAL AND
         <fs_excel>-long_text_en IS INITIAL AND
         <fs_excel>-long_text_ar IS INITIAL AND
         <fs_excel>-brand IS INITIAL AND
         <fs_excel>-material_status IS INITIAL AND
         <fs_excel>-supplier_global_sku IS INITIAL AND
         <fs_excel>-ean IS INITIAL.
        CONTINUE.
      ENDIF.

      " Basic validation - Variant Material is mandatory
      IF <fs_excel>-variant_material IS INITIAL.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = 'Variant Material is mandatory'
          field_name   = 'VARIANT_MATERIAL'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if material exists
      DATA(lv_material) = |{ <fs_excel>-variant_material ALPHA = IN WIDTH = 18 }|.
      SELECT SINGLE product FROM i_product
        WHERE product = @lv_material
        INTO @DATA(lv_mat_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = |Material { <fs_excel>-variant_material } does not exist in system|
          field_name   = 'Variant Material'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Map to MDM input structure
      APPEND VALUE #(
        row_number           = lv_row_counter
        variant_material     = lv_material
        country_of_origin    = <fs_excel>-country_of_origin
        material_description = <fs_excel>-material_description
        long_text_en         = <fs_excel>-long_text_en
        long_text_ar         = <fs_excel>-long_text_ar
        brand                = <fs_excel>-brand
        material_status      = <fs_excel>-material_status
        supplier_global_sku  = <fs_excel>-supplier_global_sku
        ean                  = <fs_excel>-ean
      ) TO lt_mdm_input.
    ENDLOOP.

    " If validation errors found, return immediately
    IF lt_results IS NOT INITIAL.
      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    " Test run - return validation success
    IF lv_test_run = abap_true.
      LOOP AT lt_mdm_input ASSIGNING FIELD-SYMBOL(<fs_input>).
        APPEND VALUE #(
          row_number   = <fs_input>-row_number
          material     = <fs_input>-variant_material
          status       = 'I'
          message_type = 'I'
          message      = 'Test run validation successful'
        ) TO lt_results.
      ENDLOOP.

      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 3: CALL MDM API
    "**********************************************************************
    CREATE OBJECT lo_mdm_handler.

    lo_mdm_handler->update_global_material(
      EXPORTING
        it_input  = lt_mdm_input
      IMPORTING
        et_output = lt_mdm_output
    ).

    " Map MDM output to results
    LOOP AT lt_mdm_output ASSIGNING FIELD-SYMBOL(<fs_mdm>).
      APPEND VALUE #(
        row_number   = <fs_mdm>-row_number
        material     = <fs_mdm>-variant_material
        status       = <fs_mdm>-message_type
        message_type = <fs_mdm>-message_type
        message      = <fs_mdm>-message
        field_name   = <fs_mdm>-field_name
      ) TO lt_results.
    ENDLOOP.

    result = VALUE #( FOR ls_res IN lt_results (
      %tky   = ls_key-%tky
      %param = ls_res
    ) ).

  ENDMETHOD.

  METHOD processsitewise.
    DATA: lt_excel_data  TYPE STANDARD TABLE OF z_a_ptp_sitewise_mat_excel,
          lt_results     TYPE STANDARD TABLE OF z_a_ptp_mat_result,
          lt_mdm_input   TYPE STANDARD TABLE OF zptpsitewisematinput_s,
          lt_mdm_output  TYPE STANDARD TABLE OF zptpsitewisematresult_s,
          lv_file_id     TYPE sysuuid_x16,
          lv_test_run    TYPE abap_boolean,
          lr_excel_data  TYPE REF TO data,
          lv_row_counter TYPE int4 VALUE 0,
          lo_mdm_handler TYPE REF TO zcl_ptp_mdm_handler.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    " Read action parameters
    READ TABLE keys INDEX 1 INTO DATA(ls_key).
    CHECK sy-subrc = 0.

    lv_file_id = ls_key-%param-file_id.
    lv_test_run = ls_key-%param-is_test_run.

    "**********************************************************************
    " PHASE 1: EXTRACT EXCEL DATA
    "**********************************************************************
    TRY.
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = 'PTP-E0002'
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_SITEWISE_MAT_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_extract).
        APPEND VALUE #(
          row_number   = 0
          material     = ''
          status       = 'E'
          message_type = 'E'
          message      = |Excel extraction failed: { lx_extract->get_text( ) }|
        ) TO lt_results.

        result = VALUE #( FOR ls_res IN lt_results (
          %tky   = ls_key-%tky
          %param = ls_res
        ) ).
        RETURN.
    ENDTRY.

    "**********************************************************************
    " PHASE 2: VALIDATE DATA
    "**********************************************************************
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
      lv_row_counter = lv_row_counter + 1.

      " Skip completely empty rows
      IF <fs_excel>-variant_material IS INITIAL AND
         <fs_excel>-site_plant IS INITIAL AND
         <fs_excel>-mrp_controller IS INITIAL AND
         <fs_excel>-country_code IS INITIAL AND
         <fs_excel>-rounding_profile IS INITIAL.
        CONTINUE.
      ENDIF.

      " Basic validation - Variant Material and Site/Plant are mandatory
      IF <fs_excel>-variant_material IS INITIAL.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = 'Variant Material is mandatory'
          field_name   = 'VARIANT_MATERIAL'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      IF <fs_excel>-site_plant IS INITIAL.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = 'Site/Plant is mandatory'
          field_name   = 'SITE_PLANT'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if material exists
      DATA(lv_material) = |{ <fs_excel>-variant_material ALPHA = IN WIDTH = 18 }|.
      SELECT SINGLE product FROM i_product
        WHERE product = @lv_material
        INTO @DATA(lv_mat_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = |Material { <fs_excel>-variant_material } does not exist in system|
          field_name   = 'Variant Material'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if plant exists
      SELECT SINGLE plant FROM i_plant
        WHERE plant = @<fs_excel>-site_plant
        INTO @DATA(lv_plant_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = |Plant { <fs_excel>-site_plant } does not exist in system|
          field_name   = 'Site/Plant'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if material-plant combination exists
      SELECT SINGLE product FROM i_productplantbasic
        WHERE product = @lv_material
          AND plant = @<fs_excel>-site_plant
        INTO @DATA(lv_marc_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-variant_material
          status       = 'E'
          message_type = 'E'
          message      = |Material { <fs_excel>-variant_material } is not maintained for Plant { <fs_excel>-site_plant }|
          field_name   = 'Material-Plant'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Map to MDM input structure
      APPEND VALUE #(
        row_number       = lv_row_counter
        variant_material = lv_material
        site_plant       = <fs_excel>-site_plant
        mrp_controller   = <fs_excel>-mrp_controller
        country_code     = <fs_excel>-country_code
        rounding_profile = <fs_excel>-rounding_profile
      ) TO lt_mdm_input.
    ENDLOOP.

    " If validation errors found, return immediately
    IF lt_results IS NOT INITIAL.
      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    " Test run - return validation success
    IF lv_test_run = abap_true.
      LOOP AT lt_mdm_input ASSIGNING FIELD-SYMBOL(<fs_input>).
        APPEND VALUE #(
          row_number   = <fs_input>-row_number
          material     = <fs_input>-variant_material
          status       = 'I'
          message_type = 'I'
          message      = 'Test run validation successful'
        ) TO lt_results.
      ENDLOOP.

      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 3: CALL MDM API
    "**********************************************************************
    CREATE OBJECT lo_mdm_handler.

    lo_mdm_handler->update_sitewise_material(
      EXPORTING
        it_input  = lt_mdm_input
      IMPORTING
        et_output = lt_mdm_output
    ).

    " Map MDM output to results
    LOOP AT lt_mdm_output ASSIGNING FIELD-SYMBOL(<fs_mdm>).
      APPEND VALUE #(
        row_number   = <fs_mdm>-row_number
        material     = <fs_mdm>-variant_material
        status       = <fs_mdm>-message_type
        message_type = <fs_mdm>-message_type
        message      = <fs_mdm>-message
        field_name   = <fs_mdm>-field_name
      ) TO lt_results.
    ENDLOOP.

    result = VALUE #( FOR ls_res IN lt_results (
      %tky   = ls_key-%tky
      %param = ls_res
    ) ).

  ENDMETHOD.

  METHOD processchar.
    DATA: lt_excel_data   TYPE STANDARD TABLE OF z_a_ptp_char_mat_excel,
          lt_results      TYPE STANDARD TABLE OF z_a_ptp_mat_result,
          lt_char_input   TYPE zcl_ptp_characteristic_handler=>tt_char_input,
          lt_char_output  TYPE zcl_ptp_characteristic_handler=>tt_char_output,
          lv_file_id      TYPE sysuuid_x16,
          lv_test_run     TYPE abap_boolean,
          lr_excel_data   TYPE REF TO data,
          lv_row_counter  TYPE int4 VALUE 0,
          lo_char_handler TYPE REF TO zcl_ptp_characteristic_handler.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    " Read action parameters
    READ TABLE keys INDEX 1 INTO DATA(ls_key).
    CHECK sy-subrc = 0.

    lv_file_id = ls_key-%param-file_id.
    lv_test_run = ls_key-%param-is_test_run.

    "**********************************************************************
    " PHASE 1: EXTRACT EXCEL DATA
    "**********************************************************************
    TRY.
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = 'PTP-E0002'
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_CHAR_MAT_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_extract).
        APPEND VALUE #(
          row_number   = 0
          material     = ''
          status       = 'E'
          message_type = 'E'
          message      = |Excel extraction failed: { lx_extract->get_text( ) }|
        ) TO lt_results.

        result = VALUE #( FOR ls_res IN lt_results (
          %tky   = ls_key-%tky
          %param = ls_res
        ) ).
        RETURN.
    ENDTRY.

    "**********************************************************************
    " PHASE 2: VALIDATE & PREPARE DATA
    "**********************************************************************
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
      lv_row_counter = lv_row_counter + 1.

      " Skip completely empty rows
      IF <fs_excel>-material_size IS INITIAL AND
         <fs_excel>-size_description IS INITIAL AND
         <fs_excel>-material_color IS INITIAL AND
         <fs_excel>-color_description IS INITIAL.
        CONTINUE.
      ENDIF.

      " Round numeric size values to remove decimal artifacts
      DATA(lv_size_value) = <fs_excel>-material_size.
      IF lv_size_value IS NOT INITIAL.
        TRY.
            " Try to convert to numeric - if successful, round it
            DATA(lv_size_numeric) = CONV decfloat34( lv_size_value ).
            " Round to 2 decimals and convert back to string, removing trailing zeros
            DATA(lv_size_rounded) = round( val = lv_size_numeric dec = 2 ).
            lv_size_value = condense( |{ lv_size_rounded }| ).
            " Remove trailing .00 if present
            IF lv_size_value CP '*.00'.
              lv_size_value = substring( val = lv_size_value len = strlen( lv_size_value ) - 3 ).
            ELSEIF lv_size_value CP '*.0'.
              lv_size_value = substring( val = lv_size_value len = strlen( lv_size_value ) - 2 ).
            ENDIF.
          CATCH cx_sy_conversion_no_number.
            " Not numeric - keep original value
        ENDTRY.
      ENDIF.

      " Map to handler input structure
      APPEND VALUE #(
        row_number        = lv_row_counter
        material_size     = lv_size_value
        size_description  = <fs_excel>-size_description
        material_color    = <fs_excel>-material_color
        color_description = <fs_excel>-color_description
      ) TO lt_char_input.
    ENDLOOP.

    " If validation errors found, return immediately
    IF lt_results IS NOT INITIAL.
      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 3: CALL CHARACTERISTIC HANDLER
    "**********************************************************************
    CREATE OBJECT lo_char_handler.

    lo_char_handler->update_characteristics(
      EXPORTING
        it_input    = lt_char_input
        iv_test_run = lv_test_run
      IMPORTING
        et_output   = lt_char_output
    ).

    " Consolidate messages by row number
    DATA: lt_grouped_output   TYPE STANDARD TABLE OF zcl_ptp_characteristic_handler=>ty_char_output,
          lv_consolidated_msg TYPE string,
          lv_consolidated_fld TYPE string,
          lv_worst_status     TYPE bapi_mtype.

    FIELD-SYMBOLS: <fs_excel_row> TYPE z_a_ptp_char_mat_excel.

    " Sort output by row number
    lt_grouped_output = lt_char_output.
    SORT lt_grouped_output BY row_number.

    " Process each row's messages
    DATA(lv_last_row) = 0.
    LOOP AT lt_grouped_output ASSIGNING FIELD-SYMBOL(<fs_char_out>).

      " New row - append previous consolidated result if exists
      IF <fs_char_out>-row_number <> lv_last_row AND lv_last_row <> 0.
        READ TABLE lt_excel_data INDEX lv_last_row ASSIGNING <fs_excel_row>.
        APPEND VALUE #(
          row_number     = lv_last_row
          material       = VALUE #( lt_grouped_output[ row_number = lv_last_row ]-material OPTIONAL )
          status         = lv_worst_status
          message_type   = lv_worst_status
          message        = lv_consolidated_msg
          field_name     = lv_consolidated_fld
        ) TO lt_results.
        CLEAR: lv_consolidated_msg, lv_consolidated_fld, lv_worst_status.
        UNASSIGN <fs_excel_row>.
      ENDIF.

      " Consolidate messages for current row
      IF lv_consolidated_msg IS INITIAL.
        lv_consolidated_msg = <fs_char_out>-message.
        lv_consolidated_fld = <fs_char_out>-field_name.
        lv_worst_status = <fs_char_out>-message_type.
      ELSE.
        lv_consolidated_msg = |{ lv_consolidated_msg }; { <fs_char_out>-message }|.
        lv_consolidated_fld = |{ lv_consolidated_fld }, { <fs_char_out>-field_name }|.
        " Determine worst status: E > W > I > S
        IF <fs_char_out>-message_type = 'E' OR
           ( <fs_char_out>-message_type = 'W' AND lv_worst_status <> 'E' ) OR
           ( <fs_char_out>-message_type = 'I' AND lv_worst_status <> 'E' AND lv_worst_status <> 'W' ).
          lv_worst_status = <fs_char_out>-message_type.
        ENDIF.
      ENDIF.

      lv_last_row = <fs_char_out>-row_number.
    ENDLOOP.

    " Append final row
    IF lv_last_row <> 0.
      READ TABLE lt_excel_data INDEX lv_last_row ASSIGNING <fs_excel_row>.
      APPEND VALUE #(
        row_number     = lv_last_row
        material       = VALUE #( lt_grouped_output[ row_number = lv_last_row ]-material OPTIONAL )
        status         = lv_worst_status
        message_type   = lv_worst_status
        message        = lv_consolidated_msg
        field_name     = lv_consolidated_fld
      ) TO lt_results.
    ENDIF.

    result = VALUE #( FOR ls_res IN lt_results (
      %tky   = ls_key-%tky
      %param = ls_res
    ) ).

  ENDMETHOD.

  METHOD processpos.
    DATA: lt_excel_data  TYPE STANDARD TABLE OF z_a_ptp_pos_mat_excel,
          lt_results     TYPE STANDARD TABLE OF z_a_ptp_mat_result,
          lt_mdm_input   TYPE STANDARD TABLE OF zptpposmatinput_s,
          lt_mdm_output  TYPE STANDARD TABLE OF zptpposmatresult_s,
          lv_file_id     TYPE sysuuid_x16,
          lv_test_run    TYPE abap_boolean,
          lr_excel_data  TYPE REF TO data,
          lv_row_counter TYPE int4 VALUE 0,
          lo_mdm_handler TYPE REF TO zcl_ptp_mdm_handler.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    " Read action parameters
    READ TABLE keys INDEX 1 INTO DATA(ls_key).
    CHECK sy-subrc = 0.

    lv_file_id = ls_key-%param-file_id.
    lv_test_run = ls_key-%param-is_test_run.

    "**********************************************************************
    " PHASE 1: EXTRACT EXCEL DATA
    "**********************************************************************
    TRY.
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = 'PTP-E0002'
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_POS_MAT_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_extract).
        APPEND VALUE #(
          row_number   = 0
          material     = ''
          status       = 'E'
          message_type = 'E'
          message      = |Excel extraction failed: { lx_extract->get_text( ) }|
        ) TO lt_results.

        result = VALUE #( FOR ls_res IN lt_results (
          %tky   = ls_key-%tky
          %param = ls_res
        ) ).
        RETURN.
    ENDTRY.

    "**********************************************************************
    " PHASE 2: VALIDATE DATA
    "**********************************************************************
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
      lv_row_counter = lv_row_counter + 1.

      " Skip completely empty rows
      IF <fs_excel>-matnr IS INITIAL AND
         <fs_excel>-vkorg IS INITIAL AND
         <fs_excel>-vtweg IS INITIAL AND
         <fs_excel>-werks IS INITIAL AND
         <fs_excel>-datae IS INITIAL AND
         <fs_excel>-rbzul IS INITIAL.
        CONTINUE.
      ENDIF.

      " Basic validation - All fields are mandatory except DATAE and RBZUL
      IF <fs_excel>-matnr IS INITIAL.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-matnr
          status       = 'E'
          message_type = 'E'
          message      = 'Variant Material is mandatory'
          field_name   = 'Variant Material'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      IF <fs_excel>-vkorg IS INITIAL.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-matnr
          status       = 'E'
          message_type = 'E'
          message      = 'Sales Organization is mandatory'
          field_name   = 'Sales Organization'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      IF <fs_excel>-vtweg IS INITIAL.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-matnr
          status       = 'E'
          message_type = 'E'
          message      = 'Distribution Channel is mandatory'
          field_name   = 'Distribution Channel'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if material exists
      DATA(lv_material) = |{ <fs_excel>-matnr ALPHA = IN WIDTH = 18 }|.
      SELECT SINGLE product FROM i_product
        WHERE product = @lv_material
        INTO @DATA(lv_mat_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-matnr
          status       = 'E'
          message_type = 'E'
          message      = |Material { <fs_excel>-matnr } does not exist in system|
          field_name   = 'Variant Material'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if sales org exists
      SELECT SINGLE salesorganization FROM i_salesorganization
        WHERE salesorganization = @<fs_excel>-vkorg
        INTO @DATA(lv_salesorg_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-matnr
          status       = 'E'
          message_type = 'E'
          message      = |Sales Organization { <fs_excel>-vkorg } does not exist in system|
          field_name   = 'Sales Organization'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if distribution channel exists
      SELECT SINGLE distributionchannel FROM i_distributionchannel
        WHERE distributionchannel = @<fs_excel>-vtweg
        INTO @DATA(lv_distchannel_check).

      IF sy-subrc <> 0.
        APPEND VALUE #(
          row_number   = lv_row_counter
          material     = <fs_excel>-matnr
          status       = 'E'
          message_type = 'E'
          message      = |Distribution Channel { <fs_excel>-vtweg } does not exist in system|
          field_name   = 'Distribution Channel'
        ) TO lt_results.
        CONTINUE.
      ENDIF.

      " Master data validation - Check if plant exists when provided
      IF <fs_excel>-werks IS NOT INITIAL.
        SELECT SINGLE plant FROM i_plant
          WHERE plant = @<fs_excel>-werks
          INTO @DATA(lv_plant_check).

        IF sy-subrc <> 0.
          APPEND VALUE #(
            row_number   = lv_row_counter
            material     = <fs_excel>-matnr
            status       = 'E'
            message_type = 'E'
            message      = |Plant { <fs_excel>-werks } does not exist in system|
            field_name   = 'Plant'
          ) TO lt_results.
          CONTINUE.
        ENDIF.
      ENDIF.

      " Map to MDM input structure
      APPEND VALUE #(
        row_number = lv_row_counter
        matnr      = lv_material
        vkorg      = <fs_excel>-vkorg
        vtweg      = <fs_excel>-vtweg
        werks      = <fs_excel>-werks
        datae      = <fs_excel>-datae
        rbzul      = <fs_excel>-rbzul
      ) TO lt_mdm_input.
    ENDLOOP.

    " If validation errors found, return immediately
    IF lt_results IS NOT INITIAL.
      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    " Test run - return validation success
    IF lv_test_run = abap_true.
      LOOP AT lt_mdm_input ASSIGNING FIELD-SYMBOL(<fs_input>).
        APPEND VALUE #(
          row_number   = <fs_input>-row_number
          material     = <fs_input>-matnr
          status       = 'I'
          message_type = 'I'
          message      = 'Test run validation successful'
        ) TO lt_results.
      ENDLOOP.

      result = VALUE #( FOR ls_res IN lt_results (
        %tky   = ls_key-%tky
        %param = ls_res
      ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 3: CALL MDM API
    "**********************************************************************
    CREATE OBJECT lo_mdm_handler.

    lo_mdm_handler->update_pos_material(
      EXPORTING
        it_input  = lt_mdm_input
      IMPORTING
        et_output = lt_mdm_output
    ).

    " Map MDM output to results
    LOOP AT lt_mdm_output ASSIGNING FIELD-SYMBOL(<fs_mdm>).
      APPEND VALUE #(
        row_number   = <fs_mdm>-row_number
        material     = <fs_mdm>-matnr
        status       = <fs_mdm>-message_type
        message_type = <fs_mdm>-message_type
        message      = <fs_mdm>-message
        field_name   = <fs_mdm>-field_name
      ) TO lt_results.
    ENDLOOP.

    result = VALUE #( FOR ls_res IN lt_results (
      %tky   = ls_key-%tky
      %param = ls_res
    ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ptp_material_update DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_z_i_ptp_material_update IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.
ENDCLASS.
