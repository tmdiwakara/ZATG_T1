CLASS lhc_reorderpurchaseorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_excel_enriched,
             row_number       TYPE int4,
             variant_material TYPE matnr,
             brand            TYPE string,
             supplier         TYPE elifn,
             supplier_vpn     TYPE idnlf,
             ean              TYPE ean11,
             manual_net_price TYPE bprei,
             document_type    TYPE bsart,
             purchase_org     TYPE ekorg,
             purchase_group   TYPE ekgrp,
             item_category    TYPE pstyp,
             plant            TYPE werks_d,
             quantity         TYPE menge_d,
             reference_po     TYPE ebeln,
             oc_reference     TYPE string,
             " Derived fields
             uom              TYPE meins,
             " Processing fields
             process_flag     TYPE abap_boolean,
             status           TYPE bapi_mtype,
             message          TYPE bapi_msg,
             field_name       TYPE string,
           END OF ty_excel_enriched.

    TYPES: BEGIN OF ty_group_key,
             document_type TYPE bsart,
             supplier      TYPE elifn,
             purchase_org  TYPE ekorg,
             plant         TYPE werks_d,
             item_category TYPE pstyp,        " Item Category for Consignment grouping
             vpn           TYPE idnlf,        " Supplier VPN for GAP brand grouping
             reference_po  TYPE ebeln,        " For Return PO (ZNB2) grouping
           END OF ty_group_key.

    TYPES: BEGIN OF ty_grouped_data,
             key   TYPE ty_group_key,
             items TYPE STANDARD TABLE OF ty_excel_enriched WITH DEFAULT KEY,
           END OF ty_grouped_data.

    TYPES: BEGIN OF ty_item_mapping,
             row_number    TYPE int4,
             document_type TYPE bsart,
             vendor        TYPE elifn,
             purch_org     TYPE ekorg,
             company_code  TYPE bukrs,
             plant         TYPE werks_d,
             item_category TYPE pstyp,
             vpn           TYPE idnlf,
             reference_po  TYPE ebeln,
             material      TYPE matnr,
           END OF ty_item_mapping.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR reorderpurchaseorder RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ reorderpurchaseorder RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK reorderpurchaseorder.

    METHODS downloadpotemplate FOR MODIFY
      IMPORTING keys FOR ACTION reorderpurchaseorder~downloadreorderpotemplate RESULT result.

    METHODS processpoexcel FOR MODIFY
      IMPORTING keys FOR ACTION reorderpurchaseorder~processreorderpoexcel RESULT result.

    "! Get GAP brand ID from parameter table
    "! @parameter rv_gap_brand_id | GAP brand identifier
    METHODS get_gap_brand_id
      RETURNING VALUE(rv_gap_brand_id) TYPE string.

ENDCLASS.

CLASS lhc_reorderpurchaseorder IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD get_gap_brand_id.
    " Retrieve GAP brand ID from configuration parameter table
    " Uses same pattern as characteristic handler for parameter retrieval
    DATA: lt_config TYPE STANDARD TABLE OF z_i_ca_parameter.

    SELECT * FROM z_i_ca_parameter
      WHERE ricefid = 'PTP-E0002'
        AND actioncode = 'BRAND_CODE'
        AND propname1 = 'GAP'
      INTO TABLE @lt_config.

    IF sy-subrc = 0.
      READ TABLE lt_config INDEX 1 ASSIGNING FIELD-SYMBOL(<config>).
      IF sy-subrc = 0.
        ASSIGN COMPONENT 'PROPERTYVAL1' OF STRUCTURE <config> TO FIELD-SYMBOL(<val1>).
        IF sy-subrc = 0.
          rv_gap_brand_id = <val1>.
        ENDIF.
      ENDIF.
    ENDIF.

    " Default value if configuration not found
    IF rv_gap_brand_id IS INITIAL.
      rv_gap_brand_id = 'GAP'.  " Default fallback
    ENDIF.

  ENDMETHOD.

  METHOD downloadpotemplate.
    READ TABLE keys INDEX 1 INTO DATA(ls_action_key_dnld).

    DATA: lt_excel_data TYPE TABLE OF z_a_ptp_reorder_po_excel,
          ls_result     TYPE z_a_ptp_reorder_po_dnld_rslt,
          lv_filename   TYPE string.

    lv_filename = |ReOrder_PO_Upload_Template.xlsx|.

    " Query existing data if filters provided (optional - for pre-filled template)
    " For now, just generate blank template

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result.

        " Define 14-column headers matching FSD template
        APPEND VALUE #( column = 1  header = 'Variant Material' ) TO lt_headers.
        APPEND VALUE #( column = 2  header = 'Brand' ) TO lt_headers.
        APPEND VALUE #( column = 3  header = 'Supplier' ) TO lt_headers.
        APPEND VALUE #( column = 4  header = 'Supplier VPN' ) TO lt_headers.
        APPEND VALUE #( column = 5  header = 'EAN' ) TO lt_headers.
        APPEND VALUE #( column = 6  header = 'Manual Net Price' ) TO lt_headers.
        APPEND VALUE #( column = 7  header = 'Document Type' ) TO lt_headers.
        APPEND VALUE #( column = 8  header = 'Purchase Org' ) TO lt_headers.
        APPEND VALUE #( column = 9  header = 'Purchase Group' ) TO lt_headers.
        APPEND VALUE #( column = 10 header = 'Item Category' ) TO lt_headers.
        APPEND VALUE #( column = 11 header = 'Plant' ) TO lt_headers.
        APPEND VALUE #( column = 12 header = 'Quantity' ) TO lt_headers.
        APPEND VALUE #( column = 13 header = 'Reference PO Number' ) TO lt_headers.
        APPEND VALUE #( column = 14 header = 'OC Reference' ) TO lt_headers.

        " Generate Excel using common utility class
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_excel_data
          it_headers    = lt_headers
          iv_sheet_name = 'ReOrder PO Upload' ).

        " Return result
        APPEND VALUE #(
          %cid                = ls_action_key_dnld-%cid
          %param-file_name    = ls_excel-filename
          %param-file_content = ls_excel-filecontent
          %param-mime_type    = ls_excel-mimetype
          %param-message_type = 'S'
          %param-message      = 'Template downloaded successfully'
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        " Error handling
        APPEND VALUE #(
          %cid                = ls_action_key_dnld-%cid
          %param-file_name    = |Error|
          %param-message_type = 'E'
          %param-message      = lx_error->get_text( )
        ) TO result.
    ENDTRY.

  ENDMETHOD.

  METHOD processpoexcel.
    " Local data declarations
    DATA: lt_excel_data     TYPE STANDARD TABLE OF z_a_ptp_reorder_po_excel,
          lt_excel_enriched TYPE STANDARD TABLE OF ty_excel_enriched,
          lt_results        TYPE STANDARD TABLE OF z_a_ptp_reorder_po_result,
          lv_row_counter    TYPE int4 VALUE 0,
          lv_file_id        TYPE sysuuid_x16,
          lv_test_run       TYPE abap_boolean,
          lr_excel_data     TYPE REF TO data.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    DATA(lo_po_ext_instance) = zcl_ptp_po_custom_field_map=>get_instance( ).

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
            iv_table_type = 'Z_A_PTP_REORDER_PO_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_extract).
        " Error extracting Excel
        APPEND VALUE #(
          row_number   = 0
          status       = 'E'
          message_type = 'E'
          message      = |Excel extraction failed: { lx_extract->get_text( ) }|
        ) TO lt_results.

        result = VALUE #( FOR ls_result IN lt_results (
          %cid   = ls_key-%cid
          %param = ls_result
        ) ).
        RETURN.
    ENDTRY.

    "**********************************************************************
    " FILTER OUT EMPTY ROWS (All key fields are INITIAL)
    "**********************************************************************
    " Remove rows where all critical fields are empty
    DELETE lt_excel_data WHERE variant_material IS INITIAL
                           AND supplier IS INITIAL
                           AND document_type IS INITIAL
                           AND purchase_org IS INITIAL
                           AND purchase_group IS INITIAL
                           AND plant IS INITIAL
                           AND quantity IS INITIAL.

    " Re-check if data is empty after filtering
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        row_number   = 0
        status       = 'W'
        message_type = 'W'
        message      = 'Excel file contains only empty rows (all filtered out)'
        field_name   = 'FILE'
      ) TO lt_results.

      result = VALUE #( FOR ls_result IN lt_results (
        %cid   = ls_key-%cid
        %param = ls_result
      ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 2: MANDATORY FIELD VALIDATIONS
    "**********************************************************************
    LOOP AT lt_excel_data INTO DATA(ls_excel).
      lv_row_counter = lv_row_counter + 1.

      DATA(ls_enriched) = CORRESPONDING ty_excel_enriched( ls_excel ).
      ls_enriched-row_number = lv_row_counter.
      ls_enriched-process_flag = abap_true.
      ls_enriched-supplier = |{ ls_excel-supplier ALPHA = IN }|.
      ls_enriched-purchase_group = |{ ls_excel-purchase_group ALPHA = IN }|.
      ls_enriched-purchase_org = |{ ls_excel-purchase_org ALPHA = IN }|.
      ls_enriched-reference_po = |{ ls_excel-reference_po ALPHA = IN }|.

      " EAN Logic: If Material is blank, lookup by EAN
      IF ls_excel-variant_material IS INITIAL AND ls_excel-ean IS NOT INITIAL.
        " Lookup material by EAN using Z_I_PTP_MEAN custom view
        SELECT SINGLE product FROM z_i_ptp_mean
          WHERE productstandardid = @ls_excel-ean
          INTO @ls_enriched-variant_material.

        IF sy-subrc = 0.
          " Material found by EAN - format with leading zeros
          ls_enriched-variant_material = |{ ls_enriched-variant_material ALPHA = IN WIDTH = 18 }|.
        ELSE.
          " EAN not found - will be caught in Phase 3 validation
          ls_enriched-variant_material = ''.
        ENDIF.
      ELSE.
        " Use provided material number
        ls_enriched-variant_material = |{ ls_excel-variant_material ALPHA = IN WIDTH = 18 }|.
      ENDIF.

      " Validate Material or EAN (At least one must be provided)
      IF ls_excel-variant_material IS INITIAL AND ls_excel-ean IS INITIAL.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Either Variant Material or EAN is mandatory'.
        ls_enriched-field_name = 'VARIANT_MATERIAL/EAN'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " Validate Supplier (Mandatory)
      IF ls_excel-supplier IS INITIAL.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Supplier is mandatory'.
        ls_enriched-field_name = 'SUPPLIER'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " Validate Document Type (Mandatory - ZNB or ZNB2)
      IF ls_excel-document_type IS INITIAL.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Document Type is mandatory'.
        ls_enriched-field_name = 'DOCUMENT_TYPE'.
        ls_enriched-process_flag = abap_false.
      ELSEIF ls_excel-document_type <> 'ZNB' AND ls_excel-document_type <> 'ZNB2'.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Document Type must be ZNB or ZNB2'.
        ls_enriched-field_name = 'DOCUMENT_TYPE'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " Validate Purchase Org (Mandatory)
      IF ls_excel-purchase_org IS INITIAL.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Purchase Org is mandatory'.
        ls_enriched-field_name = 'PURCHASE_ORG'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " Validate Purchase Group (Mandatory)
      IF ls_excel-purchase_group IS INITIAL.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Purchase Group is mandatory'.
        ls_enriched-field_name = 'PURCHASE_GROUP'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " Validate Plant (Mandatory)
      IF ls_excel-plant IS INITIAL.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Plant is mandatory'.
        ls_enriched-field_name = 'PLANT'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " Validate Quantity (Mandatory and > 0)
      IF ls_excel-quantity IS INITIAL OR ls_excel-quantity <= 0.
        ls_enriched-status = 'E'.
        ls_enriched-message = 'Quantity must be greater than zero'.
        ls_enriched-field_name = 'QUANTITY'.
        ls_enriched-process_flag = abap_false.
      ENDIF.

      " " Validate Reference PO (Mandatory for ZNB2)
      " IF ls_excel-document_type = 'ZNB2' AND ls_excel-reference_po IS INITIAL.
      "   ls_enriched-status = 'E'.
      "   ls_enriched-message = 'Reference PO is mandatory for document type ZNB2'.
      "   ls_enriched-field_name = 'REFERENCE_PO'.
      "   ls_enriched-process_flag = abap_false.
      " ENDIF.

      APPEND ls_enriched TO lt_excel_enriched.
    ENDLOOP.

    "**********************************************************************
    " PHASE 3: MASTER DATA VALIDATIONS (NO MDG - EXISTING MATERIALS ONLY)
    "**********************************************************************
    DATA: lv_system_date TYPE datum.

    lv_system_date = cl_abap_context_info=>get_system_date( ).

    LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_enriched>)
      WHERE process_flag = abap_true.

      " Validate Material exists (NO MDG - must exist)
      " Check if material was resolved (from variant_material or EAN)
      IF <fs_enriched>-variant_material IS INITIAL.
        <fs_enriched>-status = 'E'.
        <fs_enriched>-message = 'Material could not be determined - EAN not found in system'.
        <fs_enriched>-field_name = 'EAN'.
        <fs_enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      SELECT SINGLE product
        FROM i_product
        WHERE product = @<fs_enriched>-variant_material
        INTO @DATA(lv_material_check).

      IF sy-subrc <> 0.
        <fs_enriched>-status = 'E'.
        <fs_enriched>-message = 'Material does not exist in system'.
        <fs_enriched>-field_name = 'VARIANT_MATERIAL'.
        <fs_enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Supplier exists
      SELECT SINGLE supplier
        FROM i_supplier
        WHERE supplier = @<fs_enriched>-supplier
        INTO @DATA(lv_supplier_check).

      IF sy-subrc <> 0.
        <fs_enriched>-status = 'E'.
        <fs_enriched>-message = 'Supplier does not exist in system'.
        <fs_enriched>-field_name = 'SUPPLIER'.
        <fs_enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Purchase Organization
      SELECT SINGLE purchasingorganization
        FROM i_purchasingorganization
        WHERE purchasingorganization = @<fs_enriched>-purchase_org
        INTO @DATA(lv_purch_org_check).

      IF sy-subrc <> 0.
        <fs_enriched>-status = 'E'.
        <fs_enriched>-message = |Purchase Organization { <fs_enriched>-purchase_org } is not valid in system|.
        <fs_enriched>-field_name = 'PURCHASE_ORG'.
        <fs_enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR lv_purch_org_check.

      " Validate Purchase Group
      SELECT SINGLE purchasinggroup
        FROM i_purchasinggroup
        WHERE purchasinggroup = @<fs_enriched>-purchase_group
        INTO @DATA(lv_purch_group_check).

      IF sy-subrc <> 0.
        <fs_enriched>-status = 'E'.
        <fs_enriched>-message = |Purchase Group { <fs_enriched>-purchase_group } is not valid in system|.
        <fs_enriched>-field_name = 'PURCHASE_GROUP'.
        <fs_enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR lv_purch_group_check.

      " Validate Plant exists
      SELECT SINGLE plant
        FROM i_plant
        WHERE plant = @<fs_enriched>-plant
        INTO @DATA(lv_plant_check).

      IF sy-subrc <> 0.
        <fs_enriched>-status = 'E'.
        <fs_enriched>-message = 'Plant does not exist in system'.
        <fs_enriched>-field_name = 'PLANT'.
        <fs_enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Note: Item Category validation removed - not required for Re-order PO upload
      " Item Category is optional and will be validated by BAPI during PO creation
*      IF <fs_enriched>-item_category IS NOT INITIAL.
*        SELECT SINGLE purchasingdocumentitemcategory
*          FROM i_purgdocumentitemcategory
*          WHERE purchasingdocumentitemcategory = @<fs_enriched>-item_category
*          INTO @DATA(lv_item_cat_check).
*
*        IF sy-subrc <> 0.
*          <fs_enriched>-status = 'E'.
*          <fs_enriched>-message = |Item Category { <fs_enriched>-item_category } is not valid in system|.
*          <fs_enriched>-field_name = 'ITEM_CATEGORY'.
*          <fs_enriched>-process_flag = abap_false.
*          CONTINUE.
*        ENDIF.
*
*        CLEAR lv_item_cat_check.
*      ENDIF.

      " Get material UOM if not provided
      IF <fs_enriched>-uom IS INITIAL.
        SELECT SINGLE baseunit
          FROM i_product
          WHERE product = @<fs_enriched>-variant_material
          INTO @<fs_enriched>-uom.
      ENDIF.

      " Fetch price from Reference PO if provided (for ZNB2 Return POs)
      IF <fs_enriched>-reference_po IS NOT INITIAL.
        " Validate Reference PO exists
        SELECT SINGLE purchaseorder
          FROM i_purchaseorderapi01
          WHERE purchaseorder = @<fs_enriched>-reference_po
          INTO @DATA(lv_ref_po_check).

        IF sy-subrc <> 0.
          <fs_enriched>-status = 'E'.
          <fs_enriched>-message = |Reference PO { <fs_enriched>-reference_po } does not exist in system|.
          <fs_enriched>-field_name = 'REFERENCE_PO'.
          <fs_enriched>-process_flag = abap_false.
          CONTINUE.
        ENDIF.

        " Fetch net price from Reference PO item for the same material
        " If manual price is not provided, get it from reference PO
        IF <fs_enriched>-manual_net_price IS INITIAL.
          SELECT SINGLE netpriceamount
            FROM i_purchaseorderitemapi01
            WHERE purchaseorder = @<fs_enriched>-reference_po
              AND material = @<fs_enriched>-variant_material
              AND plant = @<fs_enriched>-plant
            INTO @<fs_enriched>-manual_net_price.

          " If no exact match found, try without plant restriction
          IF sy-subrc <> 0.
            SELECT SINGLE netpriceamount
              FROM i_purchaseorderitemapi01
              WHERE purchaseorder = @<fs_enriched>-reference_po
                AND material = @<fs_enriched>-variant_material
              INTO @<fs_enriched>-manual_net_price.

            IF sy-subrc <> 0.
              <fs_enriched>-status = 'E'.
              <fs_enriched>-message = |Material { <fs_enriched>-variant_material } not found in Reference PO { <fs_enriched>-reference_po }|.
              <fs_enriched>-field_name = 'REFERENCE_PO'.
              <fs_enriched>-process_flag = abap_false.
              CONTINUE.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

    ENDLOOP.

    "**********************************************************************
    " PHASE 4: DUPLICATE CHECK
    "**********************************************************************
    " Check for duplicate material within same grouping criteria
    " Grouping: document_type, supplier, purchase_org, plant, item_category, vpn (for GAP brand)
    LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_dup_check>) WHERE process_flag = abap_true.

      " Find first occurrence of this material with same grouping criteria
      READ TABLE lt_excel_enriched TRANSPORTING NO FIELDS
        WITH KEY variant_material = <fs_dup_check>-variant_material
                 document_type    = <fs_dup_check>-document_type
                 supplier         = <fs_dup_check>-supplier
                 purchase_org     = <fs_dup_check>-purchase_org
                 plant            = <fs_dup_check>-plant
                 item_category    = <fs_dup_check>-item_category
                 supplier_vpn     = <fs_dup_check>-supplier_vpn
                 process_flag     = abap_true.

      DATA(lv_first_index) = sy-tabix.

      " Count total occurrences with same grouping + material
      DATA(lv_dup_count) = 0.
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_dup_item>)
        WHERE variant_material = <fs_dup_check>-variant_material
          AND document_type    = <fs_dup_check>-document_type
          AND supplier         = <fs_dup_check>-supplier
          AND purchase_org     = <fs_dup_check>-purchase_org
          AND plant            = <fs_dup_check>-plant
          AND item_category    = <fs_dup_check>-item_category
          AND supplier_vpn     = <fs_dup_check>-supplier_vpn
          AND process_flag     = abap_true.
        lv_dup_count = lv_dup_count + 1.
      ENDLOOP.

      " Get first occurrence row number for error message
      READ TABLE lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_first_dup>) INDEX lv_first_index.

      " If current row is not the first occurrence, mark as duplicate
      IF lv_dup_count > 1 AND <fs_dup_check>-row_number > <fs_first_dup>-row_number.
        <fs_dup_check>-status = 'E'.
        <fs_dup_check>-message = |Duplicate: Material { <fs_dup_check>-variant_material }, Doc Type {
         <fs_dup_check>-document_type }, Supplier { <fs_dup_check>-supplier }, Plant { <fs_dup_check>-plant } already exists in row { <fs_first_dup>-row_number }|.
        <fs_dup_check>-field_name = 'VARIANT_MATERIAL'.
        <fs_dup_check>-process_flag = abap_false.
      ENDIF.

    ENDLOOP.

    "**********************************************************************
    " PHASE 5: STOP IF ANY ERRORS (Per FSD Question 2)
    "**********************************************************************
    READ TABLE lt_excel_enriched TRANSPORTING NO FIELDS
      WITH KEY process_flag = abap_false.

    IF sy-subrc = 0.
      " Errors found - return ALL entries (both success and error) for user review
      LOOP AT lt_excel_enriched INTO DATA(ls_all_records).
        APPEND VALUE #(
          row_number       = ls_all_records-row_number
          variant_material = ls_all_records-variant_material
          brand            = ls_all_records-brand
          supplier         = ls_all_records-supplier
          supplier_vpn     = ls_all_records-supplier_vpn
          ean              = ls_all_records-ean
          manual_net_price = ls_all_records-manual_net_price
          document_type    = ls_all_records-document_type
          purchase_org     = ls_all_records-purchase_org
          purchase_group   = ls_all_records-purchase_group
          item_category    = ls_all_records-item_category
          plant            = ls_all_records-plant
          quantity         = ls_all_records-quantity
          reference_po     = ls_all_records-reference_po
          oc_reference     = ls_all_records-oc_reference
          status           = ls_all_records-status
          message_type     = ls_all_records-status
          message          = ls_all_records-message
          field_name       = ls_all_records-field_name
        ) TO lt_results.
      ENDLOOP.

      result = VALUE #( FOR ls_result IN lt_results (
        %cid   = ls_key-%cid
        %param = ls_result
      ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 6: TEST RUN OR ACTUAL PO CREATION
    "**********************************************************************
    IF lv_test_run = abap_true.
      " Test run - return success with FULL template data for all validated rows
      LOOP AT lt_excel_enriched INTO DATA(ls_test).
        APPEND VALUE #(
          row_number       = ls_test-row_number
          variant_material = ls_test-variant_material
          brand            = ls_test-brand
          supplier         = ls_test-supplier
          supplier_vpn     = ls_test-supplier_vpn
          ean              = ls_test-ean
          manual_net_price = ls_test-manual_net_price
          document_type    = ls_test-document_type
          purchase_org     = ls_test-purchase_org
          purchase_group   = ls_test-purchase_group
          item_category    = ls_test-item_category
          plant            = ls_test-plant
          quantity         = ls_test-quantity
          reference_po     = ls_test-reference_po
          oc_reference     = ls_test-oc_reference
          status           = 'S'
          message_type     = 'S'
          message          = 'Validation successful (Test Run)'
          field_name       = ''
        ) TO lt_results.
      ENDLOOP.
    ELSE.
      "********************************************************************
      " PHASE 7: GROUPING LOGIC (Same as PO Upload)
      "********************************************************************
      DATA: lt_grouped_data TYPE STANDARD TABLE OF ty_grouped_data,
            ls_grouped      TYPE ty_grouped_data,
            lv_gap_brand_id TYPE string.

      " Get GAP brand ID from configuration
      lv_gap_brand_id = get_gap_brand_id( ).

      " Sort by grouping keys
      " Base keys: document_type, vendor (supplier), purchase_org, plant
      " Item Category: + item_category (Consignment vs Standard)
      " GAP brand: + vpn
      " NOTE: Reference PO is NOT included in grouping for ZNB2 - allows multiple reference POs in one return PO
      SORT lt_excel_enriched BY document_type supplier purchase_org plant item_category brand supplier_vpn.

      " Group items using modern GROUP BY
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_enriched_grp>)
        WHERE process_flag = abap_true
        GROUP BY ( document_type = <fs_enriched_grp>-document_type
                   supplier      = <fs_enriched_grp>-supplier
                   purchase_org  = <fs_enriched_grp>-purchase_org
                   plant         = <fs_enriched_grp>-plant
                   " Item Category grouping: Consignment (K/2) vs Standard
                   item_category = <fs_enriched_grp>-item_category
                   " GAP brand grouping: Include VPN in group key (use configured brand ID)
                   vpn           = COND #( WHEN <fs_enriched_grp>-brand = lv_gap_brand_id THEN <fs_enriched_grp>-supplier_vpn ELSE '' ) )
        ASSIGNING FIELD-SYMBOL(<fs_group>).

        CLEAR ls_grouped.
        ls_grouped-key = VALUE #(
          document_type = <fs_group>-document_type
          supplier      = <fs_group>-supplier
          purchase_org  = <fs_group>-purchase_org
          plant         = <fs_group>-plant
          item_category = <fs_group>-item_category
          vpn           = <fs_group>-vpn
          reference_po  = ''  " Clear reference_po - not used for grouping
        ).

        LOOP AT GROUP <fs_group> ASSIGNING FIELD-SYMBOL(<fs_group_item>).
          APPEND <fs_group_item> TO ls_grouped-items.
        ENDLOOP.

        APPEND ls_grouped TO lt_grouped_data.

      ENDLOOP.

      "********************************************************************
      " PHASE 8A: BUILD PO STRUCTURES FOR BATCH CREATION
      "********************************************************************
      DATA: lt_po_data      TYPE zptpbulkpocreate_t,
            ls_po_data      TYPE zptpbulkpocreate_s,
            lt_item_mapping TYPE STANDARD TABLE OF ty_item_mapping,
            lv_item_number  TYPE ebelp,
            lv_company_code TYPE bukrs,
            lv_currency     TYPE waers.

      " Build PO data for all groups
      LOOP AT lt_grouped_data ASSIGNING FIELD-SYMBOL(<fs_grouped_po>).

        CLEAR ls_po_data.

        " Get first item for header data
        READ TABLE <fs_grouped_po>-items INDEX 1 ASSIGNING FIELD-SYMBOL(<fs_first_item>).
        CHECK sy-subrc = 0.

        " Derive company code from plant
        SELECT SINGLE companycode FROM i_valuationarea
          WHERE valuationarea = @<fs_grouped_po>-key-plant
          INTO @lv_company_code.

        IF sy-subrc <> 0.
          " Plant validation error - should not happen as validated in Phase 3
          CONTINUE.
        ENDIF.

        " Get currency for company code
        SELECT SINGLE currency FROM i_companycode
          WHERE companycode = @lv_company_code
          INTO @lv_currency.

        IF sy-subrc <> 0 OR lv_currency IS INITIAL.
          lv_currency = 'AED'.  " Default currency
        ENDIF.

        " Build PO Header
        ls_po_data-po_header = VALUE #(
          doc_type  = <fs_grouped_po>-key-document_type
          vendor    = |{ <fs_grouped_po>-key-supplier ALPHA = IN }|
          purch_org = <fs_grouped_po>-key-purchase_org
          pur_group = <fs_first_item>-purchase_group
          comp_code = lv_company_code
        ).

        " Build PO Header X
        ls_po_data-po_headerx = VALUE #(
          doc_type  = abap_true
          vendor    = abap_true
          purch_org = abap_true
          pur_group = abap_true
          comp_code = abap_true
        ).

        " Header Custom Fields
        ls_po_data-po_extensionin = lo_po_ext_instance->map_bapi_po_header_extension(
          EXPORTING
            is_po_extension = VALUE #( key   = ''
                                       data  = VALUE #( zz1_oc_reference_pdh = <fs_first_item>-oc_reference )
                                       datax = VALUE #( zz1_oc_reference_pdh = abap_true ) )  ).
        " Build PO Items
        lv_item_number = 0.

        LOOP AT <fs_grouped_po>-items ASSIGNING FIELD-SYMBOL(<fs_item>).
          lv_item_number = lv_item_number + 10.

          " Track mapping: group key + material uniquely identifies each Excel row
          APPEND VALUE #(
            row_number    = <fs_item>-row_number
            document_type = <fs_grouped_po>-key-document_type
            vendor        = <fs_grouped_po>-key-supplier
            purch_org     = <fs_grouped_po>-key-purchase_org
            company_code  = lv_company_code
            plant         = <fs_grouped_po>-key-plant
            item_category = <fs_item>-item_category
            vpn           = <fs_grouped_po>-key-vpn
            reference_po  = <fs_grouped_po>-key-reference_po
            material      = |{ <fs_item>-variant_material ALPHA = IN WIDTH = 18 }|
          ) TO lt_item_mapping.

          " Build PO Item
          APPEND VALUE #(
            po_item   = lv_item_number
            material  = |{ <fs_item>-variant_material ALPHA = IN WIDTH = 18 }|
            plant     = <fs_item>-plant
            stge_loc  = 'MS01'                " Hardcoded storage location
            item_cat  = <fs_item>-item_category
            quantity  = <fs_item>-quantity
            po_unit   = <fs_item>-uom
          ) TO ls_po_data-po_item.

          " Build PO Item X
          APPEND VALUE #(
            po_item   = lv_item_number
            po_itemx  = abap_true
            material  = abap_true
            plant     = abap_true
            stge_loc  = abap_true
            item_cat  = abap_true
            quantity  = abap_true
            po_unit   = abap_true
          ) TO ls_po_data-po_itemx.

          " Build PO Conditions (ZPB0 with manual/reference price)
          " Use condition for both manual price and reference PO price
          IF <fs_item>-manual_net_price IS NOT INITIAL.

            " Add ZPB0 condition with price (from manual entry or reference PO)
            APPEND VALUE #(
              itm_number   = lv_item_number
              cond_type    = 'ZPB0'
              cond_value   = <fs_item>-manual_net_price
              conbaseval   = <fs_item>-manual_net_price
              currency     = lv_currency
              currency_iso = lv_currency
              change_id    = 'I'
            ) TO ls_po_data-po_cond.

            " Add condition control
            APPEND VALUE #(
              itm_number   = lv_item_number
              cond_type    = abap_true
              cond_value   = abap_true
              conbaseval   = abap_true
              currency     = abap_true
              currency_iso = abap_true
              change_id    = abap_true
            ) TO ls_po_data-po_condx.
          ENDIF.

        ENDLOOP.

        " Add to collection
        APPEND ls_po_data TO lt_po_data.

      ENDLOOP.

      "********************************************************************
      " PHASE 8B: CALL PO HANDLER FOR BATCH CREATION
      "********************************************************************
      IF lt_po_data IS NOT INITIAL.

        TRY.
            DATA lr_po_creator TYPE REF TO zif_ptp_bulk_po_creator.
            DATA(lo_po_handler) = zcl_ptp_bulk_po_creator=>get_instance(  ).

            " Set PO data
            lo_po_handler->set_po_data( lt_po_data ).

            " Create POs
            lo_po_handler->create_pos( ).

            " Get results
            DATA(lt_success) = lo_po_handler->get_createdpodata( ).
            DATA(lt_failed) = lo_po_handler->get_failedpodata(  ).


            "******************************************************************
            " PHASE 8C: MAP RESULTS BACK TO EXCEL ROWS
            "******************************************************************

            " Check if there are failed POs - process failures OR successes, not both
            IF lt_failed IS NOT INITIAL.
              " Process FAILED POs
              LOOP AT lt_failed ASSIGNING FIELD-SYMBOL(<fail>).

                " Get the group key from BAPI returned header/item data
                DATA(ls_group_key) = VALUE ty_group_key( ).

                READ TABLE <fail>-po_item INDEX 1 ASSIGNING FIELD-SYMBOL(<first_fail_item>).
                IF sy-subrc = 0.
                  " Extract group key from the actual BAPI return data
                  ls_group_key = VALUE #(
                    document_type = <fail>-po_header-doc_type
                    supplier      = <fail>-po_header-vendor
                    purchase_org  = <fail>-po_header-purch_org
                    plant         = <first_fail_item>-plant
                  ).
                ENDIF.

                " Loop through each item in the failed PO
                LOOP AT <fail>-po_item ASSIGNING FIELD-SYMBOL(<fail_item>).

                  " Find mapping by group key + material to get the Excel row
                  READ TABLE lt_item_mapping ASSIGNING FIELD-SYMBOL(<fail_map>)
                    WITH KEY document_type = ls_group_key-document_type
                             vendor        = ls_group_key-supplier
                             purch_org     = ls_group_key-purchase_org
                             plant         = ls_group_key-plant
                             material      = <fail_item>-material.

                  IF sy-subrc = 0.
                    " Consolidate only BAPI error messages (message_type = 'E')
                    " Exclude generic BAPI wrapper messages
                    DATA: lv_temp_msg             TYPE string,
                          lv_consolidated_message TYPE string.

                    IF <fail>-po_errors IS NOT INITIAL.
                      LOOP AT <fail>-po_errors ASSIGNING FIELD-SYMBOL(<error>)
                        WHERE type = 'E'
                          AND message NP 'No instance of object type*'
                          AND message NP '*still contains faulty items*'.
                        lv_temp_msg = <error>-message.
                        CONDENSE lv_temp_msg.

                        IF lv_consolidated_message IS INITIAL.
                          lv_consolidated_message = lv_temp_msg.
                        ELSE.
                          lv_consolidated_message = |{ lv_consolidated_message }; { lv_temp_msg }|.
                        ENDIF.
                      ENDLOOP.
                    ENDIF.

                    " If no error messages found after filtering, use default message
                    IF lv_consolidated_message IS INITIAL.
                      lv_consolidated_message = 'PO creation failed - no error message provided'.
                    ENDIF.

                    " Get enriched data for this row
                    READ TABLE lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_enrich_fail>)
                      WITH KEY row_number = <fail_map>-row_number.

                    " Return FULL template data + error for failed PO
                    APPEND VALUE #(
                      row_number       = <fail_map>-row_number
                      variant_material = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-variant_material )
                      brand            = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-brand )
                      supplier         = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-supplier )
                      supplier_vpn     = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-supplier_vpn )
                      ean              = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-ean )
                      manual_net_price = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-manual_net_price )
                      document_type    = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-document_type )
                      purchase_org     = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-purchase_org )
                      purchase_group   = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-purchase_group )
                      item_category    = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-item_category )
                      plant            = <fail_item>-plant
                      quantity         = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-quantity )
                      reference_po     = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-reference_po )
                      oc_reference     = COND #( WHEN <fs_enrich_fail> IS ASSIGNED THEN <fs_enrich_fail>-oc_reference )
                      "po_number        = <fail>-po_order
                      po_item          = <fail_item>-po_item
                      status           = 'E'
                      message_type     = 'E'
                      message          = lv_consolidated_message
                      field_name       = 'PO_CREATION'
                    ) TO lt_results.

                  ENDIF.

                ENDLOOP.

              ENDLOOP.

            ELSE.
              " Process SUCCESSFUL POs (po_order IS NOT INITIAL)
              LOOP AT lt_success ASSIGNING FIELD-SYMBOL(<success>) WHERE po_order IS NOT INITIAL.

                " Get the group key from BAPI returned header/item data
                CLEAR ls_group_key.

                READ TABLE <success>-po_item INDEX 1 ASSIGNING FIELD-SYMBOL(<first_po_item>).
                IF sy-subrc = 0.
                  ls_group_key = VALUE #(
                    document_type = <success>-po_header-doc_type
                    supplier      = <success>-po_header-vendor
                    purchase_org  = <success>-po_header-purch_org
                    plant         = <first_po_item>-plant
                  ).
                ENDIF.

                " Loop through items in this successful PO
                LOOP AT <success>-po_item ASSIGNING FIELD-SYMBOL(<success_item>).

                  " Find mapping by group key + material
                  READ TABLE lt_item_mapping ASSIGNING FIELD-SYMBOL(<map>)
                    WITH KEY document_type = ls_group_key-document_type
                             vendor        = ls_group_key-supplier
                             purch_org     = ls_group_key-purchase_org
                             plant         = ls_group_key-plant
                             material      = <success_item>-material.

                  IF sy-subrc = 0.
                    " Get enriched data for this row
                    READ TABLE lt_excel_enriched ASSIGNING FIELD-SYMBOL(<fs_enrich_success>)
                      WITH KEY row_number = <map>-row_number.

                    " SUCCESS case - return FULL template data + success info
                    APPEND VALUE #(
                      row_number       = <map>-row_number
                      variant_material = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-variant_material )
                      brand            = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-brand )
                      supplier         = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-supplier )
                      supplier_vpn     = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-supplier_vpn )
                      ean              = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-ean )
                      manual_net_price = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-manual_net_price )
                      document_type    = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-document_type )
                      purchase_org     = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-purchase_org )
                      purchase_group   = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-purchase_group )
                      item_category    = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-item_category )
                      plant            = <success_item>-plant
                      quantity         = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-quantity )
                      reference_po     = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-reference_po )
                      oc_reference     = COND #( WHEN <fs_enrich_success> IS ASSIGNED THEN <fs_enrich_success>-oc_reference )
                      po_number        = <success>-po_order
                      po_item          = <success_item>-po_item
                      status           = 'S'
                      message_type     = 'S'
                      message          = |PO { <success>-po_order } created successfully|
                      field_name       = ''
                    ) TO lt_results.

                  ENDIF.

                ENDLOOP.

              ENDLOOP.

            ENDIF.  " Close IF lt_failed IS NOT INITIAL

          CATCH cx_root INTO DATA(lx_handler_error).
            " Error calling PO handler
            APPEND VALUE #(
              row_number    = 0
              status        = 'E'
              message_type  = 'E'
              message       = |Error creating POs: { lx_handler_error->get_text( ) }|
            ) TO lt_results.
        ENDTRY.

      ENDIF.

    ENDIF.

    result = VALUE #( FOR ls_result IN lt_results (
      %cid   = ls_key-%cid
      %param = ls_result
    ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ptp_reorder_po DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_reorder_po IMPLEMENTATION.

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
