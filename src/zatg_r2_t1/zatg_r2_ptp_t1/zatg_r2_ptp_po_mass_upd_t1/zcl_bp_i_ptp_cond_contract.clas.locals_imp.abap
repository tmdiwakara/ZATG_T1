CLASS lhc_conditioncontract DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR conditioncontract RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ conditioncontract RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK conditioncontract.

    METHODS downloadcondcontracttemplate FOR MODIFY
      IMPORTING keys FOR ACTION conditioncontract~downloadcondcontracttemplate RESULT result.

    METHODS processcondcontractexcel FOR MODIFY
      IMPORTING keys FOR ACTION conditioncontract~processcondcontractexcel RESULT result.

ENDCLASS.

CLASS lhc_conditioncontract IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD downloadcondcontracttemplate.
    READ TABLE keys INDEX 1 INTO DATA(ls_action_key_dnld).

    DATA: lt_excel_data TYPE TABLE OF z_a_ptp_condcon_excel,
          ls_excel_data TYPE z_a_ptp_condcon_excel,
          lv_where      TYPE string,
          lt_where      TYPE TABLE OF string,
          lv_filename   TYPE string.

    lv_filename = |Contract_Price_Upload_Template.xlsx|.

    " Build dynamic WHERE clause based on selection parameters
    LOOP AT keys INTO DATA(key).
      CLEAR lt_where.

      " Vendor filter
      IF key-%param-vendor IS NOT INITIAL.
        APPEND |vendor = '{ key-%param-vendor }'| TO lt_where.
      ENDIF.

      " Purchasing Organization filter
      IF key-%param-purchasing_org IS NOT INITIAL.
        APPEND |purchasingorganization = '{ key-%param-purchasing_org }'| TO lt_where.
      ENDIF.

      " Purchasing Group filter
      IF key-%param-purchasing_group IS NOT INITIAL.
        APPEND |purchasinggroup = '{ key-%param-purchasing_group }'| TO lt_where.
      ENDIF.

      " Query existing data if filters provided - COMMENTED OUT FOR EMPTY TEMPLATE
*      IF lt_where IS NOT INITIAL.
*        CONCATENATE LINES OF lt_where INTO lv_where SEPARATED BY ' AND '.
*
*        " Query existing condition contracts based on filters
*        SELECT vendor,
*               valid_from,
*               valid_to,
*               material,
*               promotion,
*               dc_site,
*               vendor_funding_pct,
*               vendor_funding_amt,
*               currency,
*               purchase_price_flag,
*               markdown_flag
*          FROM z_i_ptp_cond_contract
*          WHERE (lv_where)
*          INTO CORRESPONDING FIELDS OF TABLE @lt_excel_data
*          UP TO 1000 ROWS.
*      ENDIF.

    ENDLOOP.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result.

        " Define FSD-compliant column headers (8 columns matching FSD template)
        APPEND VALUE #( column = 1  header = 'Vendor' ) TO lt_headers.
        APPEND VALUE #( column = 2  header = 'Valid From' ) TO lt_headers.
        APPEND VALUE #( column = 3  header = 'Valid To' ) TO lt_headers.
        APPEND VALUE #( column = 4  header = 'Material' ) TO lt_headers.
        APPEND VALUE #( column = 5  header = 'Promotion' ) TO lt_headers.
        APPEND VALUE #( column = 6  header = 'Site' ) TO lt_headers.
        APPEND VALUE #( column = 7  header = 'Vendor Funding %' ) TO lt_headers.
        APPEND VALUE #( column = 8  header = 'Condition Contract Type' ) TO lt_headers.

        " Generate Excel using common utility class
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_excel_data
          it_headers    = lt_headers
          iv_sheet_name = 'Contract Price Upload' ).

        " Return result
        APPEND VALUE #(
          %cid              = ls_action_key_dnld-%cid
          %param-filename    = ls_excel-filename
          %param-filecontent = ls_excel-filecontent
          %param-mimetype    = ls_excel-mimetype
          %param-filesize    = ls_excel-filesize
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        " Error handling - return error in result
        APPEND VALUE #(
          %cid            = ls_action_key_dnld-%cid
          %param-filename = |Error: { lx_error->get_text( ) }|
          %param-filesize = 0
        ) TO result.
    ENDTRY.

  ENDMETHOD.

  METHOD processcondcontractexcel.
    " Local data declarations
    DATA: lt_excel_data   TYPE STANDARD TABLE OF z_a_ptp_condcon_excel,
          lt_results      TYPE STANDARD TABLE OF z_a_ptp_condcon_result,
          ls_result       TYPE z_a_ptp_condcon_result,
          lv_row_counter  TYPE int4 VALUE 0,
          lv_file_id      TYPE sysuuid_x16,
          lv_test_run     TYPE abap_boolean,
          lr_excel_data   TYPE REF TO data,
          lt_errors       TYPE TABLE OF string,
          lt_error_fields TYPE TABLE OF string,
          lv_message_text TYPE string,
          lv_field_name   TYPE string.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    " Read action parameters
    READ TABLE keys INDEX 1 INTO DATA(ls_key).
    CHECK sy-subrc = 0.

    " Read file_id and test_run flag (matching PO/STO/PIR pattern)
    lv_file_id = ls_key-%param-file_id.
    lv_test_run = ls_key-%param-is_test_run.

    IF lv_file_id IS INITIAL.
      APPEND VALUE #(
        %cid   = ls_key-%cid
        %param = VALUE #(
          row_number = 0
          status     = 'E'
          message_type = 'E'
          message    = 'No file ID provided'
          field_name = 'FILE_ID'
        ) ) TO result.
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 1: EXTRACT EXCEL DATA
    "**********************************************************************
    TRY.
        " Extract Excel data using file_id (matching PO/STO/PIR pattern)
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = 'PTP-E0002'
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_CONDCON_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_excel_error).
        " Error extracting Excel
        APPEND VALUE #(
          %cid   = ls_key-%cid
          %param = VALUE #(
            row_number = 0
            status     = 'E'
            message_type = 'E'
            message    = |Error reading Excel file: { lx_excel_error->get_text( ) }|
            field_name = 'FILE'
          ) ) TO result.
        RETURN.
    ENDTRY.

    " Check if extraction returned data
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        %cid   = ls_key-%cid
        %param = VALUE #(
          row_number = 0
          status     = 'E'
          message_type = 'E'
          message    = 'Excel file contains no readable data - check file format'
          field_name = 'FILE'
        ) ) TO result.
      RETURN.
    ENDIF.

    "**********************************************************************
    " FILTER OUT EMPTY ROWS
    "**********************************************************************
    DELETE lt_excel_data WHERE vendor IS INITIAL
                           AND material IS INITIAL
                           AND promotion IS INITIAL
                           AND dc_site IS INITIAL
                           AND valid_from IS INITIAL
                           AND valid_to IS INITIAL.

    " Check if Excel is empty after filtering
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        %cid   = ls_key-%cid
        %param = VALUE #(
          row_number = 0
          status     = 'E'
          message_type = 'E'
          message    = 'Excel file contains no data rows'
          field_name = 'FILE'
        ) ) TO result.
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 2: FIELD VALIDATIONS (FSD Requirements)
    "**********************************************************************
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<excel>).
      lv_row_counter = lv_row_counter + 1.
      CLEAR: ls_result, lt_errors, lt_error_fields.
      ls_result-row_number = lv_row_counter.

      " Convert vendor to internal format
      DATA(lv_vendor_int) = CONV lifnr( |{ <excel>-vendor ALPHA = IN }| ).
      DATA(lv_material_int) = CONV matnr( |{ <excel>-material ALPHA = IN WIDTH = 18 }| ).

      ls_result-vendor = |{ lv_vendor_int ALPHA = OUT }|.
      ls_result-material = |{ lv_material_int ALPHA = OUT }|.
      ls_result-promotion = <excel>-promotion.

      "**********************************************************************
      " PARSE DATES FROM VARIOUS FORMATS USING cl_abap_datfm
      " Excel can send dates as strings in different formats (MM/DD/YYYY, DD.MM.YYYY, YYYY-MM-DD, etc.)
      "**********************************************************************
      DATA: lv_valid_from_str    TYPE string,
            lv_valid_to_str      TYPE string,
            lv_valid_from_parsed TYPE datum,
            lv_valid_to_parsed   TYPE datum.

      " Parse Valid From date
      IF <excel>-valid_from IS NOT INITIAL.
        " Check if it needs parsing (if it contains non-numeric characters or wrong length)
        lv_valid_from_str = |{ <excel>-valid_from }|.
        CONDENSE lv_valid_from_str NO-GAPS.

        " If not already in YYYYMMDD format (8 digits), try to parse it
        IF strlen( lv_valid_from_str ) <> 8 OR lv_valid_from_str CN '0123456789'.
          TRY.
              " Try to convert using date format utility - DD.MM.YYYY
              cl_abap_datfm=>conv_date_ext_to_int(
                EXPORTING
                  im_datext    = lv_valid_from_str
                  im_datfmdes  = '1'  " DD.MM.YYYY format
                IMPORTING
                  ex_datint    = lv_valid_from_parsed ).
              <excel>-valid_from = lv_valid_from_parsed.
            CATCH cx_abap_datfm_format_unknown cx_abap_datfm_ambiguous cx_abap_datfm_invalid_date cx_abap_datfm_no_date.
              " Try US format MM/DD/YYYY
              TRY.
                  cl_abap_datfm=>conv_date_ext_to_int(
                    EXPORTING
                      im_datext    = lv_valid_from_str
                      im_datfmdes  = '2'  " MM/DD/YYYY format
                    IMPORTING
                      ex_datint    = lv_valid_from_parsed ).
                  <excel>-valid_from = lv_valid_from_parsed.
                CATCH cx_abap_datfm_format_unknown cx_abap_datfm_ambiguous cx_abap_datfm_invalid_date cx_abap_datfm_no_date.
                  " Try ISO format MM-DD-YYYY
                  TRY.
                      cl_abap_datfm=>conv_date_ext_to_int(
                        EXPORTING
                          im_datext    = lv_valid_from_str
                          im_datfmdes  = '3'  " MM-DD-YYYY format
                        IMPORTING
                          ex_datint    = lv_valid_from_parsed ).
                      <excel>-valid_from = lv_valid_from_parsed.
                    CATCH cx_abap_datfm_format_unknown cx_abap_datfm_ambiguous cx_abap_datfm_invalid_date cx_abap_datfm_no_date.
                      " Keep original value - will fail validation
                  ENDTRY.
              ENDTRY.
          ENDTRY.
        ENDIF.
      ENDIF.

      " Parse Valid To date
      IF <excel>-valid_to IS NOT INITIAL.
        " Check if it needs parsing (if it contains non-numeric characters or wrong length)
        lv_valid_to_str = |{ <excel>-valid_to }|.
        CONDENSE lv_valid_to_str NO-GAPS.

        " If not already in YYYYMMDD format (8 digits), try to parse it
        IF strlen( lv_valid_to_str ) <> 8 OR lv_valid_to_str CN '0123456789'.
          TRY.
              " Try to convert using date format utility - DD.MM.YYYY
              cl_abap_datfm=>conv_date_ext_to_int(
                EXPORTING
                  im_datext    = lv_valid_to_str
                  im_datfmdes  = '1'  " DD.MM.YYYY format
                IMPORTING
                  ex_datint    = lv_valid_to_parsed ).
              <excel>-valid_to = lv_valid_to_parsed.
            CATCH cx_abap_datfm_format_unknown cx_abap_datfm_ambiguous cx_abap_datfm_invalid_date cx_abap_datfm_no_date.
              " Try US format MM/DD/YYYY
              TRY.
                  cl_abap_datfm=>conv_date_ext_to_int(
                    EXPORTING
                      im_datext    = lv_valid_to_str
                      im_datfmdes  = '2'  " MM/DD/YYYY format
                    IMPORTING
                      ex_datint    = lv_valid_to_parsed ).
                  <excel>-valid_to = lv_valid_to_parsed.
                CATCH cx_abap_datfm_format_unknown cx_abap_datfm_ambiguous cx_abap_datfm_invalid_date cx_abap_datfm_no_date.
                  " Try ISO format MM-DD-YYYY
                  TRY.
                      cl_abap_datfm=>conv_date_ext_to_int(
                        EXPORTING
                          im_datext    = lv_valid_to_str
                          im_datfmdes  = '3'  " MM-DD-YYYY format
                        IMPORTING
                          ex_datint    = lv_valid_to_parsed ).
                      <excel>-valid_to = lv_valid_to_parsed.
                    CATCH cx_abap_datfm_format_unknown cx_abap_datfm_ambiguous cx_abap_datfm_invalid_date cx_abap_datfm_no_date.
                      " Keep original value - will fail validation
                  ENDTRY.
              ENDTRY.
          ENDTRY.
        ENDIF.
      ENDIF.

      "**********************************************************************
      " DATE FORMAT VALIDATION
      " Note: Dates should now be in ABAP datum format (YYYYMMDD) after parsing
      "**********************************************************************

      "**********************************************************************
      " MANDATORY FIELD VALIDATIONS (FSD Lines 614-631)
      "**********************************************************************

      " 1. Vendor - Mandatory
      IF <excel>-vendor IS INITIAL.
        APPEND 'Vendor is mandatory' TO lt_errors.
        APPEND 'VENDOR' TO lt_error_fields.
      ENDIF.

      " 2. Valid From - Mandatory and must be a valid date
      IF <excel>-valid_from IS INITIAL.
        APPEND 'Valid From date is mandatory - ensure Excel date cell is formatted correctly' TO lt_errors.
        APPEND 'VALID_FROM' TO lt_error_fields.
      ELSE.
        " Validate date is not zeros
        IF <excel>-valid_from = '00000000'.
          APPEND 'Valid From date is invalid (00000000) - check Excel date format' TO lt_errors.
          APPEND 'VALID_FROM' TO lt_error_fields.
        ELSE.
          " Validate it's a plausible date by checking month/day ranges
          DATA(lv_year) = <excel>-valid_from+0(4).
          DATA(lv_month) = <excel>-valid_from+4(2).
          DATA(lv_day) = <excel>-valid_from+6(2).

          IF lv_month < 1 OR lv_month > 12.
            APPEND |Valid From date has invalid month ({ lv_month }) - Excel returned: { <excel>-valid_from }| TO lt_errors.
            APPEND 'VALID_FROM' TO lt_error_fields.
          ELSEIF lv_day < 1 OR lv_day > 31.
            APPEND |Valid From date has invalid day ({ lv_day }) - Excel returned: { <excel>-valid_from }| TO lt_errors.
            APPEND 'VALID_FROM' TO lt_error_fields.
          ELSEIF lv_year < 1900 OR lv_year > 9999.
            APPEND |Valid From date has invalid year ({ lv_year }) - Excel returned: { <excel>-valid_from }| TO lt_errors.
            APPEND 'VALID_FROM' TO lt_error_fields.
          ENDIF.
        ENDIF.
      ENDIF.

      " 3. Valid To - Mandatory and must be a valid date
      IF <excel>-valid_to IS INITIAL.
        APPEND 'Valid To date is mandatory - ensure Excel date cell is formatted correctly' TO lt_errors.
        APPEND 'VALID_TO' TO lt_error_fields.
      ELSE.
        " Validate date is not zeros
        IF <excel>-valid_to = '00000000'.
          APPEND 'Valid To date is invalid (00000000) - check Excel date format' TO lt_errors.
          APPEND 'VALID_TO' TO lt_error_fields.
        ELSE.
          " Validate it's a plausible date by checking month/day ranges
          lv_year = <excel>-valid_to+0(4).
          lv_month = <excel>-valid_to+4(2).
          lv_day = <excel>-valid_to+6(2).

          IF lv_month < 1 OR lv_month > 12.
            APPEND |Valid To date has invalid month ({ lv_month }) - Excel returned: { <excel>-valid_to }| TO lt_errors.
            APPEND 'VALID_TO' TO lt_error_fields.
          ELSEIF lv_day < 1 OR lv_day > 31.
            APPEND |Valid To date has invalid day ({ lv_day }) - Excel returned: { <excel>-valid_to }| TO lt_errors.
            APPEND 'VALID_TO' TO lt_error_fields.
          ELSEIF lv_year < 1900 OR lv_year > 9999.
            APPEND |Valid To date has invalid year ({ lv_year }) - Excel returned: { <excel>-valid_to }| TO lt_errors.
            APPEND 'VALID_TO' TO lt_error_fields.
          ENDIF.
        ENDIF.
      ENDIF.

      " 4. Valid To must be greater than Valid From
      IF <excel>-valid_from IS NOT INITIAL AND <excel>-valid_to IS NOT INITIAL.
        IF <excel>-valid_to <= <excel>-valid_from.
          APPEND 'Valid To date must be greater than Valid From date' TO lt_errors.
          APPEND 'VALID_TO' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " 5. Material OR Promotion - At least one required (FSD: "Either Material or Promotion or both can be filled in but it cannot be blank")
      IF <excel>-material IS INITIAL AND <excel>-promotion IS INITIAL.
        APPEND 'Either Material or Promotion (or both) must be provided' TO lt_errors.
        APPEND 'MATERIAL/PROMOTION' TO lt_error_fields.
      ENDIF.

      " 6. DC/Site - Mandatory
      IF <excel>-dc_site IS INITIAL.
        APPEND 'DC/Site is mandatory' TO lt_errors.
        APPEND 'DC_SITE' TO lt_error_fields.
      ENDIF.

      " 7. Vendor Funding % - Mandatory (must be > 0 and <= 100)
      IF <excel>-vendor_funding_pct IS INITIAL.
        APPEND 'Vendor Funding % is mandatory' TO lt_errors.
        APPEND 'VENDOR_FUNDING_PCT' TO lt_error_fields.
      ELSEIF <excel>-vendor_funding_pct <= 0 OR <excel>-vendor_funding_pct > 100.
        APPEND 'Vendor Funding % must be between 0 and 100' TO lt_errors.
        APPEND 'VENDOR_FUNDING_PCT' TO lt_error_fields.
      ENDIF.

      " 8. Condition Contract Type - Mandatory (must be ZVFP, ZVFM, or ZVFO)
      IF <excel>-condition_contract_type IS INITIAL.
        APPEND 'Condition Contract Type is mandatory' TO lt_errors.
        APPEND 'CONDITION_CONTRACT_TYPE' TO lt_error_fields.
      ELSEIF <excel>-condition_contract_type <> 'ZVFP' AND
             <excel>-condition_contract_type <> 'ZVFM' AND
             <excel>-condition_contract_type <> 'ZVFO'.
        APPEND 'Condition Contract Type must be ZVFP, ZVFM, or ZVFO' TO lt_errors.
        APPEND 'CONDITION_CONTRACT_TYPE' TO lt_error_fields.
      ENDIF.

      "**********************************************************************
      " PHASE 3: MASTER DATA VALIDATIONS (if basic validations passed)
      "**********************************************************************
      IF lt_errors IS INITIAL.

        " Validate Vendor exists
        IF <excel>-vendor IS NOT INITIAL.
          SELECT SINGLE supplier FROM i_supplier
            WHERE supplier = @lv_vendor_int
            INTO @DATA(lv_vendor_check).

          IF sy-subrc <> 0.
            APPEND |Vendor { ls_result-vendor } does not exist in system| TO lt_errors.
            APPEND 'VENDOR' TO lt_error_fields.
          ENDIF.
        ENDIF.

        " Validate Material exists (if provided)
        IF <excel>-material IS NOT INITIAL.
          SELECT SINGLE product FROM i_product
            WHERE product = @lv_material_int
            INTO @DATA(lv_material_check).

          IF sy-subrc <> 0.
            APPEND |Material { ls_result-material } does not exist in system| TO lt_errors.
            APPEND 'MATERIAL' TO lt_error_fields.
          ENDIF.
        ENDIF.

        " Validate DC/Site (Plant) exists
        IF <excel>-dc_site IS NOT INITIAL.
          SELECT SINGLE plant FROM i_plant
            WHERE plant = @<excel>-dc_site
            INTO @DATA(lv_plant_check).

          IF sy-subrc <> 0.
            APPEND |DC/Site { <excel>-dc_site } does not exist in system| TO lt_errors.
            APPEND 'DC_SITE' TO lt_error_fields.
          ENDIF.
        ENDIF.

      ENDIF.

      "**********************************************************************
      " PHASE 4: PROCESS OR LOG ERRORS
      "**********************************************************************
      IF lt_errors IS INITIAL.
        " All validations passed - ready for BAPI call
        ls_result-status = 'S'.
        ls_result-message_type = 'S'.
        ls_result-message = |Validation successful - ready to create condition contract|.
      ELSE.
        " Consolidate all validation errors
        DATA(lv_consolidated_message) = ||.
        DATA(lv_consolidated_fields) = ||.

        LOOP AT lt_errors INTO lv_message_text.
          DATA(lv_error_index) = sy-tabix.
          READ TABLE lt_error_fields INDEX lv_error_index INTO lv_field_name.

          IF lv_consolidated_message IS INITIAL.
            lv_consolidated_message = lv_message_text.
            lv_consolidated_fields = lv_field_name.
          ELSE.
            lv_consolidated_message = |{ lv_consolidated_message }; { lv_message_text }|.
            lv_consolidated_fields = |{ lv_consolidated_fields }, { lv_field_name }|.
          ENDIF.
        ENDLOOP.

        ls_result-status = 'E'.
        ls_result-message_type = 'E'.
        ls_result-message = lv_consolidated_message.
        ls_result-field_name = lv_consolidated_fields.
      ENDIF.

      APPEND ls_result TO lt_results.

    ENDLOOP.

    "**********************************************************************
    " PHASE 5: CHECK FOR DUPLICATE ROWS
    "**********************************************************************
    TYPES: BEGIN OF ty_dup_key,
             vendor     TYPE lifnr,
             valid_from TYPE datum,
             valid_to   TYPE datum,
             material   TYPE matnr,
             promotion  TYPE waktion,
             dc_site    TYPE werks_d,
             row_number TYPE int4,
           END OF ty_dup_key.

    DATA: lt_dup_check TYPE SORTED TABLE OF ty_dup_key
                       WITH UNIQUE KEY vendor valid_from valid_to material promotion dc_site,
          ls_dup_key   TYPE ty_dup_key.

    LOOP AT lt_excel_data ASSIGNING <excel>.
      lv_row_counter = sy-tabix.

      " Only check rows that passed validation
      READ TABLE lt_results WITH KEY row_number = lv_row_counter status = 'S'
        TRANSPORTING NO FIELDS.

      IF sy-subrc = 0.
        ls_dup_key-vendor = |{ <excel>-vendor ALPHA = IN }|.
        ls_dup_key-valid_from = <excel>-valid_from.
        ls_dup_key-valid_to = <excel>-valid_to.
        ls_dup_key-material = |{ <excel>-material ALPHA = IN WIDTH = 18 }|.
        ls_dup_key-promotion = |{ <excel>-promotion ALPHA = IN }|.
        ls_dup_key-dc_site = <excel>-dc_site.
        ls_dup_key-row_number = lv_row_counter.

        TRY.
            INSERT ls_dup_key INTO TABLE lt_dup_check.
          CATCH cx_sy_itab_duplicate_key.
            " Found duplicate - update result to error
            READ TABLE lt_results ASSIGNING FIELD-SYMBOL(<dup_result>)
              WITH KEY row_number = lv_row_counter.
            IF sy-subrc = 0.
              <dup_result>-status = 'E'.
              <dup_result>-message_type = 'E'.
              <dup_result>-message = |Duplicate row - same combination exists at another row|.
              <dup_result>-field_name = 'DUPLICATE'.
            ENDIF.
        ENDTRY.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " PHASE 6: DERIVE PURCHASING ORG AND COMPANY CODE FROM DC/SITE
    "**********************************************************************
    TYPES: BEGIN OF ty_enriched_row,
             vendor                  TYPE lifnr,
             valid_from              TYPE datum,
             valid_to                TYPE datum,
             material                TYPE matnr,
             promotion               TYPE c LENGTH 40,
             dc_site                 TYPE werks_d,
             vendor_funding_pct      TYPE p LENGTH 5 DECIMALS 2,
             condition_contract_type TYPE c LENGTH 4,
             purch_org               TYPE ekorg,
             comp_code               TYPE bukrs,
             row_number              TYPE int4,
           END OF ty_enriched_row.

    DATA: lt_enriched TYPE TABLE OF ty_enriched_row,
          ls_enriched TYPE ty_enriched_row.

    " Derive Purchasing Org and Company Code from DC/Site (Plant)
    DATA: lt_plant_data TYPE STANDARD TABLE OF ty_enriched_row,
          lv_purch_org  TYPE ekorg,
          lv_val_area   TYPE bwkey,
          lv_comp_code  TYPE bukrs.

    LOOP AT lt_excel_data ASSIGNING <excel>.
      lv_row_counter = sy-tabix.

      " Only process rows that passed all validations
      READ TABLE lt_results WITH KEY row_number = lv_row_counter status = 'S'
        TRANSPORTING NO FIELDS.

      IF sy-subrc = 0.
        CLEAR: ls_enriched, lv_purch_org, lv_val_area, lv_comp_code.

        " Derive Purchasing Organization and Company Code from Plant using association path
        SELECT SINGLE plant~defaultpurchasingorganization,
                      valuationarea~companycode
          FROM i_plant AS plant
          LEFT OUTER JOIN i_valuationarea AS valuationarea
            ON plant~valuationarea = valuationarea~valuationarea
          WHERE plant~plant = @<excel>-dc_site
          INTO (@lv_purch_org, @lv_comp_code).

        IF sy-subrc <> 0 OR lv_purch_org IS INITIAL OR lv_comp_code IS INITIAL.
          " Fallback: Use defaults from working example if derivation fails
          IF lv_purch_org IS INITIAL.
            lv_purch_org = 'Z002'.
          ENDIF.
          IF lv_comp_code IS INITIAL.
            lv_comp_code = '1000'.
          ENDIF.
        ENDIF.

        " Store enriched data for grouping
        ls_enriched-vendor = |{ <excel>-vendor ALPHA = IN }|.
        ls_enriched-valid_from = <excel>-valid_from.
        ls_enriched-valid_to = <excel>-valid_to.
        ls_enriched-material = <excel>-material.
        ls_enriched-promotion = <excel>-promotion.
        ls_enriched-dc_site = <excel>-dc_site.
        ls_enriched-vendor_funding_pct = <excel>-vendor_funding_pct.
        ls_enriched-condition_contract_type = <excel>-condition_contract_type.
        ls_enriched-purch_org = lv_purch_org.
        ls_enriched-comp_code = lv_comp_code.
        ls_enriched-row_number = lv_row_counter.
        APPEND ls_enriched TO lt_enriched.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " PHASE 7: GROUP ROWS BY VENDOR/DATES/CONDITION CONTRACT TYPE
    "**********************************************************************
    " FSD: "Condition Contract will be split based on Vendor and Condition Contract Type"

    " Define item type first (used by group type)
    TYPES: BEGIN OF ty_contract_item,
             row_number         TYPE int4,
             material           TYPE matnr,
             promotion          TYPE waktion,
             dc_site            TYPE werks_d,
             vendor_funding_pct TYPE p LENGTH 5 DECIMALS 2,
           END OF ty_contract_item.

    TYPES: BEGIN OF ty_group_key,
             vendor        TYPE lifnr,
             valid_from    TYPE datum,
             valid_to      TYPE datum,
             purch_org     TYPE ekorg,
             purch_group   TYPE ekgrp,
             comp_code     TYPE bukrs,
             contract_type TYPE c LENGTH 4,
           END OF ty_group_key.

    TYPES: BEGIN OF ty_contract_group,
             vendor        TYPE lifnr,
             valid_from    TYPE datum,
             valid_to      TYPE datum,
             purch_org     TYPE ekorg,
             purch_group   TYPE ekgrp,
             company_code  TYPE bukrs,
             contract_type TYPE c LENGTH 4,
             items         TYPE TABLE OF ty_contract_item WITH DEFAULT KEY,
           END OF ty_contract_group.

    DATA: lt_groups    TYPE TABLE OF ty_contract_group,
          ls_group     TYPE ty_contract_group,
          lt_group_map TYPE SORTED TABLE OF ty_group_key WITH UNIQUE KEY primary_key
                        COMPONENTS vendor valid_from valid_to purch_org comp_code contract_type.

    FIELD-SYMBOLS: <enriched> LIKE LINE OF lt_enriched.

    LOOP AT lt_enriched ASSIGNING <enriched>.
      DATA(ls_group_key) = VALUE ty_group_key(
        vendor = <enriched>-vendor
        valid_from = <enriched>-valid_from
        valid_to = <enriched>-valid_to
        purch_org = <enriched>-purch_org
        purch_group = 'Z59'  " Default purchasing group
        comp_code = <enriched>-comp_code
        contract_type = <enriched>-condition_contract_type ).

      " Check if this group already exists
      READ TABLE lt_group_map WITH TABLE KEY
        vendor = ls_group_key-vendor
        valid_from = ls_group_key-valid_from
        valid_to = ls_group_key-valid_to
        purch_org = ls_group_key-purch_org
        comp_code = ls_group_key-comp_code
        contract_type = ls_group_key-contract_type
        TRANSPORTING NO FIELDS.

      IF sy-subrc <> 0.
        " New group - create it
        INSERT ls_group_key INTO TABLE lt_group_map.

        APPEND VALUE #(
          vendor = ls_group_key-vendor
          valid_from = ls_group_key-valid_from
          valid_to = ls_group_key-valid_to
          purch_org = ls_group_key-purch_org
          purch_group = ls_group_key-purch_group
          company_code = ls_group_key-comp_code
          contract_type = <enriched>-condition_contract_type
        ) TO lt_groups ASSIGNING FIELD-SYMBOL(<group>).
      ELSE.
        " Existing group - find it (must match all group key fields)
        READ TABLE lt_groups ASSIGNING <group>
          WITH KEY vendor = ls_group_key-vendor
                   valid_from = ls_group_key-valid_from
                   valid_to = ls_group_key-valid_to
                   purch_org = ls_group_key-purch_org
                   company_code = ls_group_key-comp_code
                   contract_type = ls_group_key-contract_type.
      ENDIF.

      " Add item to group
      IF <group> IS ASSIGNED.
        APPEND VALUE #(
          row_number = <enriched>-row_number
          material = |{ <enriched>-material ALPHA = IN WIDTH = 18 }|
          promotion = |{ <enriched>-promotion ALPHA = IN }|
          dc_site = <enriched>-dc_site
          vendor_funding_pct = <enriched>-vendor_funding_pct
        ) TO <group>-items.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " PHASE 8: CREATE CONDITION CONTRACTS VIA FM WRAPPER CLASS
    " Only if ALL rows passed validation (no errors)
    "**********************************************************************

    " Check if any row has validation errors
    READ TABLE lt_results WITH KEY status = 'E' TRANSPORTING NO FIELDS.

    IF sy-subrc = 0.
      " At least one row has errors - DO NOT create any contracts
      " Return all validation results to user
      result = VALUE #( FOR ls IN lt_results
                        ( %cid   = ls_key-%cid
                          %param = ls ) ).
      RETURN.
    ENDIF.

    " All rows passed validation - proceed with contract creation
    DATA: lo_fm_wrapper      TYPE REF TO zcl_ptp_cond_contract_fm,
          lt_handler_groups  TYPE zptpcondcontractgroup_tt,
          ls_handler_group   TYPE zptpcondcontractgroup_s,
          lt_handler_results TYPE zptpcondcontractresult_tt,
          lt_row_to_contract TYPE SORTED TABLE OF ty_enriched_row
                              WITH UNIQUE KEY row_number.

    " Get FM wrapper instance
    lo_fm_wrapper = zcl_ptp_cond_contract_fm=>get_instance( ).

    " Convert internal groups to handler format
    LOOP AT lt_groups INTO DATA(ls_internal_group).
      CLEAR ls_handler_group.

      " Map group header
      ls_handler_group-vendor = ls_internal_group-vendor.
      ls_handler_group-valid_from = ls_internal_group-valid_from.
      ls_handler_group-valid_to = ls_internal_group-valid_to.
      ls_handler_group-purch_org = ls_internal_group-purch_org.
      ls_handler_group-purch_group = ls_internal_group-purch_group.
      ls_handler_group-company_code = ls_internal_group-company_code.
      ls_handler_group-contract_type = ls_internal_group-contract_type.

      " Map items
      LOOP AT ls_internal_group-items INTO DATA(ls_internal_item).
        APPEND VALUE #(
          row_number = ls_internal_item-row_number
          material = ls_internal_item-material
          promotion = ls_internal_item-promotion
          dc_site = ls_internal_item-dc_site
          vendor_funding_pct = ls_internal_item-vendor_funding_pct
        ) TO ls_handler_group-items.
      ENDLOOP.

      APPEND ls_handler_group TO lt_handler_groups.
    ENDLOOP.

    " Call FM wrapper class to create contracts
    lo_fm_wrapper->create_contracts_batch(
      EXPORTING it_groups  = lt_handler_groups
      IMPORTING et_results = lt_handler_results ).

    "**********************************************************************
    " PHASE 9: MAP HANDLER RESULTS BACK TO EXCEL ROWS
    "**********************************************************************
    " Build lookup table for enriched rows
    lt_row_to_contract = lt_enriched.

    " Process handler results and map back to original Excel rows
    LOOP AT lt_handler_results INTO DATA(ls_handler_result).
      " Find all rows that belong to this contract by checking enriched data (match full group key)
      " Note: vendor is already in internal format with leading zeros in both tables
      LOOP AT lt_enriched ASSIGNING <enriched>
        WHERE vendor = ls_handler_result-vendor
          AND valid_from = ls_handler_result-valid_from
          AND valid_to = ls_handler_result-valid_to
          AND purch_org = ls_handler_result-purch_org
          AND comp_code = ls_handler_result-comp_code
          AND condition_contract_type = ls_handler_result-contract_type.

        " Update the result for this row
        READ TABLE lt_results ASSIGNING FIELD-SYMBOL(<final_result>)
          WITH KEY row_number = <enriched>-row_number.

        IF sy-subrc = 0 AND <final_result>-status = 'S'.
          " Update with contract number and status
          <final_result>-contract_number = ls_handler_result-contract_number.
          <final_result>-status = ls_handler_result-status.
          <final_result>-message_type = ls_handler_result-status.  " 'S' or 'E'

          " Consolidate BAPI messages
          IF ls_handler_result-messages IS NOT INITIAL.
            DATA(lv_bapi_messages) = ||.
            LOOP AT ls_handler_result-messages INTO DATA(ls_bapi_msg).
              IF lv_bapi_messages IS INITIAL.
                lv_bapi_messages = ls_bapi_msg-message.
              ELSE.
                lv_bapi_messages = |{ lv_bapi_messages }; { ls_bapi_msg-message }|.
              ENDIF.
            ENDLOOP.

            IF ls_handler_result-status = 'S'.
              <final_result>-message = |Contract { ls_handler_result-contract_number } created successfully|.
            ELSE.
              <final_result>-message = lv_bapi_messages.
            ENDIF.
          ELSE.
            IF ls_handler_result-status = 'S'.
              <final_result>-message = |Contract { ls_handler_result-contract_number } created successfully|.
            ELSE.
              <final_result>-message = 'Contract creation failed - see error messages'.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    " Return results
    IF lt_results IS INITIAL.
      APPEND VALUE #(
        %cid   = ls_key-%cid
        %param = VALUE #(
          row_number = 0
          status     = 'S'
          message_type = 'S'
          message    = 'No data processed'
        ) ) TO result.
    ELSE.
      result = VALUE #( FOR ls IN lt_results
                        ( %cid   = ls_key-%cid
                          %param = ls ) ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ptp_cond_contract DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_cond_contract IMPLEMENTATION.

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
