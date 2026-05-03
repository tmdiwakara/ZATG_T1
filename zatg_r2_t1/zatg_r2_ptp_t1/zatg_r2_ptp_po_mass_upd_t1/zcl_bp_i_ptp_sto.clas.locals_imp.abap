CLASS lhc_stocktransportorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_excel_enriched,
             row_number       TYPE int4,
             serial_number    TYPE int4,
             purch_org        TYPE ekorg,
             purch_group      TYPE ekgrp,
             supplying_plant  TYPE werks_d,
             receiving_plant  TYPE werks_d,
             material         TYPE matnr,
             quantity         TYPE menge_d,
             supplier_number  TYPE lifnr,
             return_sto       TYPE abap_boolean,
             " Derived fields
             document_type    TYPE bsart,
             item_category    TYPE pstyp,
             company_code     TYPE bukrs,
             sup_company_code TYPE bukrs,
             rec_company_code TYPE bukrs,
             currency         TYPE waers,
             storage_location TYPE lgort_d,
             " Processing fields
             process_flag     TYPE abap_boolean,
             status           TYPE bapi_mtype,
             message          TYPE bapi_msg,
             field_name       TYPE string,
           END OF ty_excel_enriched.

    TYPES: BEGIN OF ty_group_key,
             document_type   TYPE bsart,
             purch_org       TYPE ekorg,
             company_code    TYPE bukrs,
             supplying_plant TYPE werks_d,
             receiving_plant TYPE werks_d,
             item_category   TYPE pstyp,
           END OF ty_group_key.

    TYPES: BEGIN OF ty_grouped_data,
             key   TYPE ty_group_key,
             items TYPE STANDARD TABLE OF ty_excel_enriched WITH DEFAULT KEY,
           END OF ty_grouped_data.

    TYPES: BEGIN OF ty_item_mapping,
             row_number      TYPE int4,
             " Grouping key components for unique identification (per FSD)
             document_type   TYPE bsart,
             purch_org       TYPE ekorg,
             company_code    TYPE bukrs,
             supplying_plant TYPE werks_d,
             receiving_plant TYPE werks_d,
             item_category   TYPE pstyp,
             " Material makes it unique within the group
             material        TYPE matnr,
           END OF ty_item_mapping.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR stocktransportorder RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ stocktransportorder RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK stocktransportorder.

    METHODS download_template FOR MODIFY
      IMPORTING keys FOR ACTION stocktransportorder~downloadstotemplate RESULT result.

    METHODS process_excel FOR MODIFY
      IMPORTING keys FOR ACTION stocktransportorder~processstoexcel RESULT result.

ENDCLASS.

CLASS lhc_stocktransportorder IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD download_template.
    READ TABLE keys INDEX 1 INTO DATA(ls_action_key_dnld).

    DATA: lt_excel_data TYPE TABLE OF z_a_ptp_sto_excel,
          ls_excel_data TYPE z_a_ptp_sto_excel,
          ls_result     TYPE z_a_ptp_sto_dnld_rslt,
          lv_where      TYPE string,
          lt_where      TYPE TABLE OF string,
          lv_filename   TYPE string.

    lv_filename = |STO_Upload_Template.xlsx|.

    " Build dynamic WHERE clause based on selection parameters
    LOOP AT keys INTO DATA(key).
      CLEAR lt_where.

      " Supplying Plant filter
      IF key-%param-supplying_plant IS NOT INITIAL.
        APPEND |supplyingplant = '{ key-%param-supplying_plant }'| TO lt_where.
      ENDIF.

      " Receiving Plant filter
      IF key-%param-receiving_plant IS NOT INITIAL.
        APPEND |plant = '{ key-%param-receiving_plant }'| TO lt_where.
      ENDIF.

      " Material filter
      IF key-%param-material IS NOT INITIAL.
        APPEND |material = '{ key-%param-material }'| TO lt_where.
      ENDIF.

      " Purchasing Organization filter
      IF key-%param-purchasing_organization IS NOT INITIAL.
        APPEND |purchasingorganization = '{ key-%param-purchasing_organization }'| TO lt_where.
      ENDIF.

      " Purchasing Group filter
      IF key-%param-purchasing_group IS NOT INITIAL.
        APPEND |purchasinggroup = '{ key-%param-purchasing_group }'| TO lt_where.
      ENDIF.

      " Document Type filter
      IF key-%param-document_type IS NOT INITIAL.
        APPEND |purchaseordertype = '{ key-%param-document_type }'| TO lt_where.
      ENDIF.

      " Query existing data if filters provided - COMMENTED OUT FOR EMPTY TEMPLATE
*      IF lt_where IS NOT INITIAL.
*        CONCATENATE LINES OF lt_where INTO lv_where SEPARATED BY ' AND '.
*
*        " Select data from I_PurchaseOrderAPI01 based on filters
*        SELECT poitem~purchaseorderitem AS serial_number,
*               po~purchasingorganization AS purchasing_organization,
*               po~purchasinggroup AS purchasing_group,
*               po~supplyingplant AS supplying_plant,
*               poitem~plant AS receiving_plant,
*               poitem~material,
*               poitem~orderquantity AS quantity,
*               poitem~zz1_vendor_ekpo_pdi AS supplier_number,
*               CASE WHEN poitem~isreturnsitem = @abap_true THEN 'X' ELSE ' ' END AS return_sto
*          FROM i_purchaseorderapi01 AS po
*          INNER JOIN i_purchaseorderitemapi01 AS poitem
*            ON po~purchaseorder = poitem~purchaseorder
*          WHERE ( po~purchaseordertype = 'ZUB'
*               OR po~purchaseordertype = 'ZINT'
*               OR po~purchaseordertype = 'ZRIR'
*               OR po~purchaseordertype = 'ZRIN' )
*            AND (lv_where)
*          INTO CORRESPONDING FIELDS OF TABLE @lt_excel_data
*          UP TO 1000 ROWS.
*
*        " Map data with proper formatting
*        LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
*          " Remove leading zeros from material for display
*          <fs_excel>-material = |{ <fs_excel>-material ALPHA = OUT }|.
*        ENDLOOP.
*      ENDIF.

    ENDLOOP.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result.

        " Define FSD-compliant column headers (matching template columns)
        APPEND VALUE #( column = 1 header = 'Serial Number' ) TO lt_headers.
        APPEND VALUE #( column = 2 header = 'Purchasing Organization' ) TO lt_headers.
        APPEND VALUE #( column = 3 header = 'Purchasing Group' ) TO lt_headers.
        APPEND VALUE #( column = 4 header = 'Supplying Plant' ) TO lt_headers.
        APPEND VALUE #( column = 5 header = 'Receiving Plant' ) TO lt_headers.
        APPEND VALUE #( column = 6 header = 'Material' ) TO lt_headers.
        APPEND VALUE #( column = 7 header = 'Quantity' ) TO lt_headers.
        APPEND VALUE #( column = 8 header = 'Supplier Number' ) TO lt_headers.
        APPEND VALUE #( column = 9 header = 'Return STO' ) TO lt_headers.

        " Generate Excel using common utility class
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_excel_data
          it_headers    = lt_headers
          iv_sheet_name = 'STO Upload' ).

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

  METHOD process_excel.
    " Local data declarations
    DATA: lt_excel_data     TYPE STANDARD TABLE OF z_a_ptp_sto_excel,
          lt_excel_enriched TYPE STANDARD TABLE OF ty_excel_enriched,
          lt_grouped_data   TYPE STANDARD TABLE OF ty_grouped_data,
          lt_results        TYPE STANDARD TABLE OF z_a_ptp_sto_result,
          lt_item_mapping   TYPE STANDARD TABLE OF ty_item_mapping,
          lt_po_data        TYPE zptpbulkpocreate_t,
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
            iv_table_type = 'Z_A_PTP_STO_EXCEL'
          IMPORTING
            er_excel_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_excel_error).
        " Error extracting Excel
        APPEND VALUE #(
          row_number    = 0
          serial_number = 0
          status        = 'E'
          message       = |Error reading Excel file: { lx_excel_error->get_text( ) }|
          field_name    = 'FILE'
        ) TO lt_results.

        " Return error result
        LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<err_result>).
          APPEND VALUE #(
            %cid   = keys[ 1 ]-%cid
            %param = CORRESPONDING #( <err_result> )
          ) TO result.
        ENDLOOP.
        RETURN.
    ENDTRY.

    " Check if Excel is empty
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        row_number    = 0
        serial_number = 0
        status        = 'E'
        message       = 'Excel file contains no data rows'
        field_name    = 'FILE'
      ) TO lt_results.

      result = VALUE #( FOR ls_key2 IN keys (
        %cid   = ls_key2-%cid
        %param = lt_results[ 1 ]
      ) ).
      RETURN.
    ENDIF.

    " Filter out completely empty rows (all fields blank)
    DELETE lt_excel_data WHERE purchasing_organization IS INITIAL
                            AND purchasing_group IS INITIAL
                            AND supplying_plant IS INITIAL
                            AND receiving_plant IS INITIAL
                            AND material IS INITIAL
                            AND quantity IS INITIAL.

    " Re-check if Excel has data after filtering empty rows
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        row_number    = 0
        serial_number = 0
        status        = 'E'
        message       = 'Excel file contains only empty rows'
        field_name    = 'FILE'
      ) TO lt_results.

      result = VALUE #( FOR ls_key2 IN keys (
        %cid   = ls_key2-%cid
        %param = lt_results[ 1 ]
      ) ).
      RETURN.
    ENDIF.

    " Assign row numbers for tracking
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<excel>).
      lv_row_counter = lv_row_counter + 1.
      APPEND INITIAL LINE TO lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched>).

      " Map Excel fields to enriched structure
      <enriched>-serial_number    = <excel>-serial_number.
      <enriched>-purch_org         = <excel>-purchasing_organization.
      <enriched>-purch_group       = <excel>-purchasing_group.
      <enriched>-supplying_plant   = <excel>-supplying_plant.
      <enriched>-receiving_plant   = <excel>-receiving_plant.
      <enriched>-material          = |{ <excel>-material ALPHA = IN WIDTH = 18 }|.  " Convert to 18-char internal format
      <enriched>-quantity          = <excel>-quantity.
      <enriched>-supplier_number   = |{ <excel>-supplier_number ALPHA = IN }|.
      <enriched>-return_sto        = <excel>-return_sto.
      <enriched>-row_number        = lv_row_counter.
      <enriched>-process_flag      = abap_true.

      " Use provided serial number or generate one
      IF <enriched>-serial_number IS INITIAL.
        <enriched>-serial_number = lv_row_counter.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " PHASE 2: FIELD VALIDATIONS
    "**********************************************************************
    LOOP AT lt_excel_enriched ASSIGNING <enriched>.

      " Validate mandatory fields
      IF <enriched>-purch_org IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Purchasing Organization is mandatory'.
        <enriched>-field_name = 'PURCH_ORG'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Purchase Organization exists
      SELECT SINGLE purchasingorganization
        FROM i_purchasingorganization
        WHERE purchasingorganization = @<enriched>-purch_org
        INTO @DATA(lv_purch_org_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Purchase Organization { <enriched>-purch_org } is not valid in system|.
        <enriched>-field_name = 'PURCH_ORG'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR lv_purch_org_check.

      IF <enriched>-purch_group IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Purchase Group is mandatory'.
        <enriched>-field_name = 'PURCH_GROUP'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Purchase Group exists
      SELECT SINGLE purchasinggroup
        FROM i_purchasinggroup
        WHERE purchasinggroup = @<enriched>-purch_group
        INTO @DATA(lv_purch_group_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Purchase Group { <enriched>-purch_group } is not valid in system|.
        <enriched>-field_name = 'PURCH_GROUP'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR lv_purch_group_check.

      IF <enriched>-supplying_plant IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Supplying Plant is mandatory'.
        <enriched>-field_name = 'SUPPLYING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Supplying Plant exists
      SELECT SINGLE plant
        FROM i_plant
        WHERE plant = @<enriched>-supplying_plant
        INTO @DATA(lv_supp_plant_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Supplying Plant { <enriched>-supplying_plant } is not valid in system|.
        <enriched>-field_name = 'SUPPLYING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR lv_supp_plant_check.

      IF <enriched>-receiving_plant IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Receiving Plant is mandatory'.
        <enriched>-field_name = 'RECEIVING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Receiving Plant exists
      SELECT SINGLE plant
        FROM i_plant
        WHERE plant = @<enriched>-receiving_plant
        INTO @DATA(lv_recv_plant_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Receiving Plant { <enriched>-receiving_plant } is not valid in system|.
        <enriched>-field_name = 'RECEIVING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      CLEAR lv_recv_plant_check.

      IF <enriched>-material IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Material is mandatory'.
        <enriched>-field_name = 'MATERIAL'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      IF <enriched>-quantity IS INITIAL OR <enriched>-quantity <= 0.
        <enriched>-status = 'E'.
        <enriched>-message = 'Quantity must be greater than zero'.
        <enriched>-field_name = 'QUANTITY'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate plants are different
      IF <enriched>-supplying_plant = <enriched>-receiving_plant.
        <enriched>-status = 'E'.
        <enriched>-message = 'Supplying Plant and Receiving Plant must be different'.
        <enriched>-field_name = 'RECEIVING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

    ENDLOOP.

    " Add validation errors to results
    LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE status = 'E'.
      APPEND VALUE #(
        row_number    = <enriched>-row_number
        serial_number = <enriched>-serial_number
        status        = <enriched>-status
        message_type  = 'E'
        message       = <enriched>-message
        field_name    = <enriched>-field_name
        purchasing_organization = <enriched>-purch_org
        purchasing_group        = <enriched>-purch_group
        supplying_plant         = <enriched>-supplying_plant
        receiving_plant         = <enriched>-receiving_plant
        material                = <enriched>-material
        quantity                = <enriched>-quantity
        supplier_number         = <enriched>-supplier_number
        return_sto              = <enriched>-return_sto
      ) TO lt_results.
    ENDLOOP.

    "**********************************************************************
    " PHASE 3: DERIVATIONS AND ENRICHMENT
    "**********************************************************************
    LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE process_flag = abap_true.

      " Derive company codes from plants
      SELECT SINGLE companycode FROM i_valuationarea
        WHERE valuationarea = @<enriched>-supplying_plant
        INTO @<enriched>-sup_company_code.

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Supplying Plant { <enriched>-supplying_plant } not found in system|.
        <enriched>-field_name = 'SUPPLYING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      SELECT SINGLE companycode FROM i_valuationarea
        WHERE valuationarea = @<enriched>-receiving_plant
        INTO @<enriched>-rec_company_code.

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Receiving Plant { <enriched>-receiving_plant } not found in system|.
        <enriched>-field_name = 'RECEIVING_PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Set company code for header (use receiving plant's company code)
      <enriched>-company_code = <enriched>-rec_company_code.

      " Derive currency from company code
      SELECT SINGLE currency FROM i_companycode
        WHERE companycode = @<enriched>-company_code
        INTO @<enriched>-currency.

      IF sy-subrc <> 0 OR <enriched>-currency IS INITIAL.
        <enriched>-currency = 'AED'.  " Default currency
      ENDIF.

      " Set storage location (hardcoded)
      <enriched>-storage_location = 'MS01'.

      " Determine document type based on company codes and return flag
      IF <enriched>-return_sto = abap_true OR <enriched>-return_sto = 'X'.
        " Return STO
        IF <enriched>-sup_company_code = <enriched>-rec_company_code.
          <enriched>-document_type = 'ZRIR'.  " Intra-company Return
          <enriched>-item_category = 'U'.
        ELSE.
          <enriched>-document_type = 'ZRIN'.  " Inter-company Return
          <enriched>-item_category = ''.      " Blank
        ENDIF.
      ELSE.
        " Normal STO
        IF <enriched>-sup_company_code = <enriched>-rec_company_code.
          <enriched>-document_type = 'ZUB'.   " Intra-company
          <enriched>-item_category = 'U'.
        ELSE.
          <enriched>-document_type = 'ZINT'.  " Inter-company
          <enriched>-item_category = ''.      " Blank
        ENDIF.
      ENDIF.

      " Validate material exists
      SELECT SINGLE product FROM i_product
        WHERE product = @<enriched>-material
        INTO @DATA(lv_material_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Material { <enriched>-material } does not exist in system|.
        <enriched>-field_name = 'MATERIAL'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate supplier if provided
      IF <enriched>-supplier_number IS NOT INITIAL.
        SELECT SINGLE supplier FROM i_supplier
          WHERE supplier = @<enriched>-supplier_number
          INTO @DATA(lv_supplier_check).

        IF sy-subrc <> 0.
          <enriched>-status = 'E'.
          <enriched>-message = |Supplier { <enriched>-supplier_number } does not exist in system|.
          <enriched>-field_name = 'SUPPLIER_NUMBER'.
          <enriched>-process_flag = abap_false.
          CONTINUE.
        ENDIF.
      ENDIF.

    ENDLOOP.

    " Add enrichment errors to results
    LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE status = 'E' AND process_flag = abap_false.
      READ TABLE lt_results WITH KEY row_number = <enriched>-row_number TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.  " Not already in results
        APPEND VALUE #(
          row_number    = <enriched>-row_number
          serial_number = <enriched>-serial_number
          status        = <enriched>-status
          message_type  = 'E'
          message       = <enriched>-message
          field_name    = <enriched>-field_name
          purchasing_organization = <enriched>-purch_org
          purchasing_group        = <enriched>-purch_group
          supplying_plant         = <enriched>-supplying_plant
          receiving_plant         = <enriched>-receiving_plant
          material                = <enriched>-material
          quantity                = <enriched>-quantity
          supplier_number         = <enriched>-supplier_number
          return_sto              = <enriched>-return_sto
        ) TO lt_results.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " PHASE 4: DUPLICATE CHECK
    "**********************************************************************
    LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE process_flag = abap_true.

      " Find first occurrence of this combination
      READ TABLE lt_excel_enriched TRANSPORTING NO FIELDS
        WITH KEY material = <enriched>-material
                 supplying_plant = <enriched>-supplying_plant
                 receiving_plant = <enriched>-receiving_plant
                 purch_org = <enriched>-purch_org
                 purch_group = <enriched>-purch_group
                 supplier_number = <enriched>-supplier_number
                 return_sto = <enriched>-return_sto
                 process_flag = abap_true.

      DATA(lv_first_index) = sy-tabix.

      " Count total occurrences
      DATA(lv_dup_count) = 0.
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<dup_check>)
        WHERE material = <enriched>-material
          AND supplying_plant = <enriched>-supplying_plant
          AND receiving_plant = <enriched>-receiving_plant
          AND purch_org = <enriched>-purch_org
          AND purch_group = <enriched>-purch_group
          AND supplier_number = <enriched>-supplier_number
          AND return_sto = <enriched>-return_sto
          AND process_flag = abap_true.
        lv_dup_count = lv_dup_count + 1.
      ENDLOOP.

      " Get first occurrence row number for error message
      READ TABLE lt_excel_enriched ASSIGNING FIELD-SYMBOL(<first_dup>) INDEX lv_first_index.

      " If current row is not the first occurrence, mark as duplicate
      IF lv_dup_count > 1 AND <enriched>-row_number > <first_dup>-row_number.
        <enriched>-status = 'E'.
        <enriched>-message = |Duplicate: Material { <enriched>-material }, Suppl Plant { <enriched>-supplying_plant }, Recv Plant { <enriched>-receiving_plant }, Supplier { <enriched>-supplier_number } already exists in row { <first_dup>-row_number }|.
        <enriched>-field_name = 'MATERIAL'.
        <enriched>-process_flag = abap_false.

        APPEND VALUE #(
          row_number    = <enriched>-row_number
          serial_number = <enriched>-serial_number
          status        = 'E'
          message       = <enriched>-message
          field_name    = 'MATERIAL'
          message_type  = 'E'
          purchasing_organization = <enriched>-purch_org
          purchasing_group        = <enriched>-purch_group
          supplying_plant         = <enriched>-supplying_plant
          receiving_plant         = <enriched>-receiving_plant
          material                = <enriched>-material
          quantity                = <enriched>-quantity
          supplier_number         = <enriched>-supplier_number
          return_sto              = <enriched>-return_sto
        ) TO lt_results.
      ENDIF.

    ENDLOOP.

    " Stop processing if there are any validation errors
    READ TABLE lt_excel_enriched TRANSPORTING NO FIELDS
      WITH KEY process_flag = abap_false.

    IF sy-subrc = 0.
      " Errors found - return ALL entries (both success and error) for user review
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<all_records>).
        APPEND VALUE #(
          %cid   = keys[ 1 ]-%cid
          %param = VALUE #(
            row_number    = <all_records>-row_number
            serial_number = <all_records>-serial_number
            status        = <all_records>-status
            message_type  = <all_records>-status
            message       = <all_records>-message
            field_name    = <all_records>-field_name
            purchasing_organization = <all_records>-purch_org
            purchasing_group        = <all_records>-purch_group
            supplying_plant         = <all_records>-supplying_plant
            receiving_plant         = <all_records>-receiving_plant
            material                = <all_records>-material
            quantity                = <all_records>-quantity
            supplier_number         = <all_records>-supplier_number
            return_sto              = <all_records>-return_sto
          )
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 5: GROUPING LOGIC (Per FSD Specifications)
    "**********************************************************************
    DATA: ls_grouped TYPE ty_grouped_data.

    " Sort by grouping keys (per FSD)
    SORT lt_excel_enriched BY document_type purch_org company_code supplying_plant receiving_plant item_category.

    " Group items using modern GROUP BY (per FSD grouping criteria)
    LOOP AT lt_excel_enriched ASSIGNING <enriched>
      WHERE process_flag = abap_true
      GROUP BY ( document_type   = <enriched>-document_type
                 purch_org       = <enriched>-purch_org
                 company_code    = <enriched>-company_code
                 supplying_plant = <enriched>-supplying_plant
                 receiving_plant = <enriched>-receiving_plant
                 item_category   = <enriched>-item_category )
      ASSIGNING FIELD-SYMBOL(<group>).

      CLEAR ls_grouped.
      ls_grouped-key = VALUE #(
        document_type   = <group>-document_type
        purch_org       = <group>-purch_org
        company_code    = <group>-company_code
        supplying_plant = <group>-supplying_plant
        receiving_plant = <group>-receiving_plant
        item_category   = <group>-item_category
      ).

      LOOP AT GROUP <group> ASSIGNING FIELD-SYMBOL(<group_item>).
        APPEND <group_item> TO ls_grouped-items.
      ENDLOOP.

      APPEND ls_grouped TO lt_grouped_data.

    ENDLOOP.

    "**********************************************************************
    " PHASE 6: BUILD PO STRUCTURES AND CALL HANDLER (if not test run)
    "**********************************************************************
    IF lv_test_run = abap_false.

      DATA: ls_po_data     TYPE zptpbulkpocreate_s,
            lv_item_number TYPE ebelp.

      " Build PO data for all groups
      LOOP AT lt_grouped_data ASSIGNING FIELD-SYMBOL(<grouped_po>).

        CLEAR ls_po_data.

        " Get first item for header data
        READ TABLE <grouped_po>-items INDEX 1 ASSIGNING FIELD-SYMBOL(<first_item>).
        CHECK sy-subrc = 0.

        " Build PO Header using component assignment (strict mode compatibility)
        ls_po_data-po_header-doc_type   = <grouped_po>-key-document_type.
        ls_po_data-po_header-suppl_plnt = <grouped_po>-key-supplying_plant.
        ls_po_data-po_header-purch_org  = <grouped_po>-key-purch_org.
        ls_po_data-po_header-pur_group  = <first_item>-purch_group.  " From item (not in grouping key per FSD)
        ls_po_data-po_header-comp_code  = <grouped_po>-key-company_code.
        ls_po_data-po_header-currency   = <first_item>-currency.
        ls_po_data-po_header-suppl_vend = |{ <grouped_po>-key-supplying_plant ALPHA = IN }|.  " For STO, vendor is supplying plant (convert to internal format)

        " For ZINT and ZRIN (Inter-company only) - set vendor to supplying plant
        " For ZRIR and ZUB (Intra-company) - DO NOT set vendor (only suppl_vend)
        IF <grouped_po>-key-document_type = 'ZINT'
           OR <grouped_po>-key-document_type = 'ZRIN'.
          ls_po_data-po_header-vendor = |{ <grouped_po>-key-supplying_plant ALPHA = IN }|.
        ENDIF.

        " Build PO Header X
        ls_po_data-po_headerx-doc_type   = abap_true.
        ls_po_data-po_headerx-suppl_plnt = abap_true.
        ls_po_data-po_headerx-purch_org  = abap_true.
        ls_po_data-po_headerx-pur_group  = abap_true.
        ls_po_data-po_headerx-comp_code  = abap_true.
        ls_po_data-po_headerx-currency   = abap_true.
        ls_po_data-po_headerx-suppl_vend = abap_true.  " Always set for STO (supplying plant)

        " Set vendor flag for ZINT and ZRIN (Inter-company only)
        " For ZRIR and ZUB (Intra-company) - DO NOT set vendor flag
        IF <grouped_po>-key-document_type = 'ZINT'
           OR <grouped_po>-key-document_type = 'ZRIN'.
          ls_po_data-po_headerx-vendor = abap_true.
        ENDIF.

        " Build PO Items
        lv_item_number = 0.

        LOOP AT <grouped_po>-items ASSIGNING FIELD-SYMBOL(<item>).
          lv_item_number = lv_item_number + 10.

          " Track mapping: group key + material uniquely identifies each Excel row (per FSD)
          APPEND VALUE #(
            row_number      = <item>-row_number
            document_type   = <grouped_po>-key-document_type
            purch_org       = <grouped_po>-key-purch_org
            company_code    = <grouped_po>-key-company_code
            supplying_plant = <grouped_po>-key-supplying_plant
            receiving_plant = <grouped_po>-key-receiving_plant
            item_category   = <grouped_po>-key-item_category
            material        = <item>-material
          ) TO lt_item_mapping.

          " Build PO Item - let type be inferred from table
          APPEND VALUE #(
            po_item  = lv_item_number
            material = <item>-material
            plant    = <item>-receiving_plant
            stge_loc = <item>-storage_location
            item_cat = <grouped_po>-key-item_category
            quantity = <item>-quantity
            po_unit  = 'EA'
          ) TO ls_po_data-po_item.

          " Build PO Item X
          APPEND VALUE #(
            po_item  = lv_item_number
            po_itemx = abap_true
            material = abap_true
            plant    = abap_true
            stge_loc = abap_true
            item_cat = abap_true
            quantity = abap_true
            po_unit  = abap_true
          ) TO ls_po_data-po_itemx.

          " Note: Supplier number will be updated via RAP BO after PO creation
          IF <item>-supplier_number IS NOT INITIAL.
            DATA(ls_po_extension) = lo_po_ext_instance->map_bapi_po_item_extension(
              EXPORTING
                is_po_extension = VALUE #( key = lv_item_number
                                           data = VALUE #( zz1_vendor_po_pdi = <item>-supplier_number )
                                           datax = VALUE #( zz1_vendor_po_pdi = abap_true ) )
                iv_item_no      = lv_item_number ).
            APPEND VALUE #( ls_po_extension[ 1 ] ) TO ls_po_data-po_extensionin.
          ENDIF.
        ENDLOOP.

        " Add to collection
        APPEND ls_po_data TO lt_po_data.

      ENDLOOP.

      " Call PO Handler for batch creation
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
            DATA(lt_failed)  = lo_po_handler->get_failedpodata( ).

            "**********************************************************************
            " PHASE 7: MAP RESULTS BACK TO EXCEL ROWS (Group + Material Matching)
            "**********************************************************************

            " Check if there are failed POs - process failures OR successes, not both
            IF lt_failed IS NOT INITIAL.
              " Process FAILED POs
              LOOP AT lt_failed ASSIGNING FIELD-SYMBOL(<fail>).

                " Get the group key from BAPI returned header/item data
                DATA(ls_group_key) = VALUE ty_group_key( ).

                READ TABLE <fail>-po_item INDEX 1 ASSIGNING FIELD-SYMBOL(<first_fail_item>).
                IF sy-subrc = 0.
                  " Extract group key from the actual BAPI return data (per FSD grouping)
                  ls_group_key = VALUE #(
                    document_type   = <fail>-po_header-doc_type
                    purch_org       = <fail>-po_header-purch_org
                    company_code    = <fail>-po_header-comp_code
                    supplying_plant = <fail>-po_header-suppl_plnt
                    receiving_plant = <first_fail_item>-plant
                    item_category   = <first_fail_item>-item_cat
                  ).
                ENDIF.

                " Loop through each item in the failed PO
                LOOP AT <fail>-po_item ASSIGNING FIELD-SYMBOL(<fail_item>).

                  " Find mapping by group key + material to get the Excel row (per FSD)
                  READ TABLE lt_item_mapping ASSIGNING FIELD-SYMBOL(<fail_map>)
                    WITH KEY document_type   = ls_group_key-document_type
                             purch_org       = ls_group_key-purch_org
                             company_code    = ls_group_key-company_code
                             supplying_plant = ls_group_key-supplying_plant
                             receiving_plant = ls_group_key-receiving_plant
                             item_category   = ls_group_key-item_category
                             material        = <fail_item>-material.

                  IF sy-subrc = 0.
                    " Consolidate only BAPI error messages (type = 'E')
                    " Exclude generic BAPI wrapper messages
                    DATA: lv_temp_msg             TYPE string,
                          lv_consolidated_message TYPE string.

                    IF <fail>-po_errors IS NOT INITIAL.
                      LOOP AT <fail>-po_errors ASSIGNING FIELD-SYMBOL(<error>)
                        WHERE type = 'E'
                          AND message NP 'No instance of object type*'
                          AND message NP '*still contains faulty items*'.
                        " Trim each individual message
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
                      lv_consolidated_message = 'STO creation failed - no error message provided'.
                    ENDIF.

                    APPEND VALUE #(
                      row_number      = <fail_map>-row_number
                      serial_number   = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-serial_number OPTIONAL )
                      document_type   = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-document_type OPTIONAL )
                      purchasing_organization = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-purch_org OPTIONAL )
                      purchasing_group        = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-purch_group OPTIONAL )
                      supplying_plant = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-supplying_plant OPTIONAL )
                      receiving_plant = <fail_item>-plant
                      material        = <fail_item>-material
                      quantity        = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-quantity OPTIONAL )
                      supplier_number = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-supplier_number OPTIONAL )
                      return_sto      = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-return_sto OPTIONAL )
                      status          = 'E'
                      message_type    = 'E'
                      message         = lv_consolidated_message
                      field_name      = 'STO_CREATION'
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
                  " Extract group key from the actual BAPI return data (per FSD grouping)
                  ls_group_key = VALUE #(
                    document_type   = <success>-po_header-doc_type
                    purch_org       = <success>-po_header-purch_org
                    company_code    = <success>-po_header-comp_code
                    supplying_plant = <success>-po_header-suppl_plnt
                    receiving_plant = <first_po_item>-plant
                    item_category   = <first_po_item>-item_cat
                  ).
                ENDIF.

                " Loop through items in this successful PO
                LOOP AT <success>-po_item ASSIGNING FIELD-SYMBOL(<success_item>).

                  " Find mapping by group key + material (UNIQUE per FSD!)
                  READ TABLE lt_item_mapping ASSIGNING FIELD-SYMBOL(<map>)
                    WITH KEY document_type   = ls_group_key-document_type
                             purch_org       = ls_group_key-purch_org
                             company_code    = ls_group_key-company_code
                             supplying_plant = ls_group_key-supplying_plant
                             receiving_plant = ls_group_key-receiving_plant
                             item_category   = ls_group_key-item_category
                             material        = <success_item>-material.

                  IF sy-subrc = 0.
                    " SUCCESS case - map back to Excel row
                    APPEND VALUE #(
                      row_number      = <map>-row_number
                      serial_number   = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-serial_number OPTIONAL )
                      sto_number      = <success>-po_order
                      sto_item        = <success_item>-po_item
                      document_type   = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-document_type OPTIONAL )
                      purchasing_organization = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-purch_org OPTIONAL )
                      purchasing_group        = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-purch_group OPTIONAL )
                      supplying_plant         = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-supplying_plant OPTIONAL )
                      receiving_plant         = <success_item>-plant
                      material                = <success_item>-material
                      quantity                = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-quantity OPTIONAL )
                      supplier_number         = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-supplier_number OPTIONAL )
                      return_sto              = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-return_sto OPTIONAL )
                      status          = 'S'
                      message_type    = 'S'
                      message         = |STO { <success>-po_order } created successfully|
                      field_name      = ''
                    ) TO lt_results.

                  ENDIF.

                ENDLOOP.

              ENDLOOP.

            ENDIF.  " Close IF lt_failed IS NOT INITIAL

            "**********************************************************************
            " PHASE 8: UPDATE CUSTOM FIELDS USING RAP BO (for successful POs)
            "**********************************************************************
            " Collect all items that need supplier number update
            DATA: lt_po_items_update TYPE TABLE FOR UPDATE i_purchaseordertp_2\\purchaseorderitem.

            LOOP AT lt_success ASSIGNING <success> WHERE po_order IS NOT INITIAL.

              " Loop through items in this successful PO
              LOOP AT <success>-po_item ASSIGNING <success_item>.

                " Find mapping by group key + material to get supplier number
                READ TABLE lt_item_mapping ASSIGNING <map>
                  WITH KEY document_type   = ls_group_key-document_type
                           purch_org       = ls_group_key-purch_org
                           company_code    = ls_group_key-company_code
                           supplying_plant = ls_group_key-supplying_plant
                           receiving_plant = ls_group_key-receiving_plant
                           item_category   = ls_group_key-item_category
                           material        = <success_item>-material.

                IF sy-subrc = 0.
                  " Get supplier number from enriched data
                  READ TABLE lt_excel_enriched ASSIGNING <enriched>
                    WITH KEY row_number = <map>-row_number.

                  IF sy-subrc = 0 AND <enriched>-supplier_number IS NOT INITIAL.
                    " Add to update collection
                    APPEND VALUE #(
                      purchaseorder     = <success>-po_order
                      purchaseorderitem = <success_item>-po_item
                      zz1_vendor_ekpo_pdi = <enriched>-supplier_number
                      %control-zz1_vendor_ekpo_pdi = if_abap_behv=>mk-on
                    ) TO lt_po_items_update.
                  ENDIF.
                ENDIF.

              ENDLOOP.
            ENDLOOP.

            " Execute RAP update if there are items to update
            IF lt_po_items_update IS NOT INITIAL.
              TRY.
                  MODIFY ENTITIES OF i_purchaseordertp_2
                    ENTITY purchaseorderitem
                      UPDATE FIELDS ( zz1_vendor_ekpo_pdi )
                      WITH lt_po_items_update
                    FAILED DATA(ls_failed)
                    REPORTED DATA(ls_reported).

                  " Check for update errors
                  IF ls_failed IS NOT INITIAL.
                    " Log update failures (optional - can add to results if needed)
                    LOOP AT ls_failed-purchaseorderitem ASSIGNING FIELD-SYMBOL(<failed_item>).
                      " Could add warning message to results here
                    ENDLOOP.
                  ENDIF.

                CATCH cx_root INTO DATA(lx_rap_error).
                  " Log RAP update error but don't fail the entire process
                  " The POs were already created successfully
              ENDTRY.
            ENDIF.

          CATCH cx_root INTO DATA(lx_handler_error).
            " Error calling PO handler
            APPEND VALUE #(
              row_number    = 0
              serial_number = 0
              status        = 'E'
              message_type  = 'E'
              message       = |Error creating STOs: { lx_handler_error->get_text( ) }|
              purchasing_organization = ''
              purchasing_group        = ''
              supplying_plant         = ''
              receiving_plant         = ''
              material                = ''
              quantity                = 0
              supplier_number         = ''
              return_sto              = ''
            ) TO lt_results.
        ENDTRY.

      ENDIF.

    ELSE.
      "**********************************************************************
      " TEST RUN MODE - Return validation success without creating POs
      "**********************************************************************
      LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE process_flag = abap_true.
        APPEND VALUE #(
          row_number    = <enriched>-row_number
          serial_number = <enriched>-serial_number
          document_type = <enriched>-document_type
          purchasing_organization = <enriched>-purch_org
          purchasing_group        = <enriched>-purch_group
          supplying_plant         = <enriched>-supplying_plant
          receiving_plant         = <enriched>-receiving_plant
          material                = <enriched>-material
          quantity                = <enriched>-quantity
          supplier_number         = <enriched>-supplier_number
          return_sto              = <enriched>-return_sto
          status                  = 'I'
          message_type            = 'I'
          message                 = |Test run: Would create { <enriched>-document_type } STO|
        ) TO lt_results.
      ENDLOOP.

    ENDIF.

    " Map results to output
    result = VALUE #( FOR ls_result IN lt_results (
      %cid   = ls_key-%cid
      %param = ls_result
    ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ptp_sto DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_sto IMPLEMENTATION.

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
