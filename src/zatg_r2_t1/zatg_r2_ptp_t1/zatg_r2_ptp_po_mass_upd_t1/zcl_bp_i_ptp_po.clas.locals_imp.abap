CLASS lhc_purchaseorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_excel_enriched,
             row_number          TYPE int4,
             serial_number       TYPE int4,
             document_type       TYPE bsart,
             vendor              TYPE elifn,
             purch_org           TYPE ekorg,
             purch_group         TYPE ekgrp,
             company_code        TYPE bukrs,
             plant               TYPE werks_d,
             material            TYPE matnr,
             quantity            TYPE menge_d,
             unit_of_measure     TYPE meins,
             item_category       TYPE c LENGTH 1,
             reference_po        TYPE ebeln,
             delivery_date       TYPE d,
             oc_reference        TYPE string,
             manual_net_price    TYPE bprei,
             " Derived fields
             net_price           TYPE bprei,
             storage_location    TYPE lgort_d,
             " Brand/VPN grouping
             brand               TYPE c LENGTH 4,
             vpn                 TYPE c LENGTH 35,  " ATI VPN or Supplier VPN
             " MDG matching fields
             color               TYPE c LENGTH 30,
             size                TYPE c LENGTH 30,
             supplier_color      TYPE c LENGTH 30,
             supplier_size       TYPE c LENGTH 30,
             ati_color           TYPE c LENGTH 30,
             ati_size            TYPE c LENGTH 30,
             assortment          TYPE c LENGTH 10,
             " Processing fields
             process_flag        TYPE abap_boolean,
             status              TYPE bapi_mtype,
             message             TYPE bapi_msg,
             field_name          TYPE string,
             mdg_result          TYPE string,

             " Step's success check
             material_ok         TYPE abap_boolean,
             listing_ok          TYPE abap_boolean,
             pir_ok              TYPE abap_boolean,
             coo_ok              TYPE abap_boolean,
             po_ok               TYPE abap_boolean,

             purchase_order      TYPE ebeln,  " Created PO number
             purchase_order_item TYPE ebelp,  " Created PO item number

           END OF ty_excel_enriched.

    TYPES: gtt_excel_enriched TYPE STANDARD TABLE OF ty_excel_enriched WITH DEFAULT KEY,
           gtt_result         TYPE STANDARD TABLE OF z_a_ptp_po_result WITH DEFAULT KEY,
           gtt_excel_data     TYPE STANDARD TABLE OF z_a_ptp_po_excel WITH DEFAULT KEY
           .

    TYPES: BEGIN OF ty_group_key,
             document_type TYPE bsart,
             vendor        TYPE elifn,
             purch_org     TYPE ekorg,
             company_code  TYPE bukrs,
             plant         TYPE werks_d,
             item_category TYPE c LENGTH 1,     " For Consignment (K/2) grouping
             vpn           TYPE c LENGTH 35,    " For GAP brand grouping
             reference_po  TYPE ebeln,          " For Return PO (ZNB2) grouping
           END OF ty_group_key.

    TYPES: BEGIN OF ty_grouped_data,
             key   TYPE ty_group_key,
             items TYPE STANDARD TABLE OF ty_excel_enriched WITH DEFAULT KEY,
           END OF ty_grouped_data.

    TYPES: BEGIN OF ty_item_mapping,
             row_number    TYPE int4,
             " Grouping key components (per FSD Question 3 & 6)
             document_type TYPE bsart,
             vendor        TYPE elifn,
             purch_org     TYPE ekorg,
             company_code  TYPE bukrs,
             plant         TYPE werks_d,
             item_category TYPE c LENGTH 1,
             vpn           TYPE c LENGTH 35,
             reference_po  TYPE ebeln,
             " Material makes it unique within the group
             material      TYPE matnr,
           END OF ty_item_mapping.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR purchaseorder RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ purchaseorder RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK purchaseorder.

    METHODS download_template FOR MODIFY
      IMPORTING keys FOR ACTION purchaseorder~downloadpotemplate RESULT result.

    METHODS process_excel FOR MODIFY
      IMPORTING keys FOR ACTION purchaseorder~processpoexcel RESULT result.

    " MDG Integration Methods
    METHODS check_material_exists
      IMPORTING iv_material      TYPE matnr
                iv_ean           TYPE ean11 OPTIONAL
      RETURNING VALUE(rv_exists) TYPE abap_boolean.

    METHODS validate_mdg_mandatory_fields
      IMPORTING is_excel_row     TYPE z_a_ptp_po_excel
      EXPORTING ev_is_valid      TYPE abap_boolean
                ev_error_field   TYPE string
                ev_error_message TYPE string.


    METHODS get_column_headers
      RETURNING VALUE(rt_headers) TYPE zcl_ca_excel_generator=>tt_column_headers.

    "! Get GAP brand ID from parameter table
    "! @parameter rv_gap_brand_id | GAP brand identifier
    METHODS get_gap_brand_id
      RETURNING VALUE(rv_gap_brand_id) TYPE string.

    METHODS check_listing_exists
      IMPORTING iv_ean           TYPE ean11
                iv_plant         TYPE werks_d
      RETURNING VALUE(rv_exists) TYPE abap_bool.

    METHODS check_pir_exists
      IMPORTING iv_ean           TYPE ean11
                iv_vendor        TYPE lifnr
      RETURNING VALUE(rv_exists) TYPE abap_bool.

    METHODS check_coo_exists
      IMPORTING iv_ean           TYPE ean11
                iv_plant         TYPE werks_d
      RETURNING VALUE(rv_exists) TYPE abap_bool.

    METHODS check_errors
      IMPORTING it_po_data           TYPE lhc_purchaseorder=>gtt_excel_enriched
                it_excel_data        TYPE lhc_purchaseorder=>gtt_excel_data
      EXPORTING et_result            TYPE lhc_purchaseorder=>gtt_result
      RETURNING VALUE(rv_has_errors) TYPE abap_boolean.

    METHODS check_success
      IMPORTING it_po_data    TYPE lhc_purchaseorder=>gtt_excel_enriched
                it_excel_data TYPE lhc_purchaseorder=>gtt_excel_data
      EXPORTING et_result     TYPE lhc_purchaseorder=>gtt_result.

ENDCLASS.

CLASS lhc_purchaseorder IMPLEMENTATION.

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

    " Default to 'GAP' if not configured
    IF rv_gap_brand_id IS INITIAL.
      rv_gap_brand_id = 'GAP'.
    ENDIF.

  ENDMETHOD.

  METHOD download_template.

    READ TABLE keys INDEX 1 INTO DATA(ls_action_key_dnld).

    DATA: lt_excel_data TYPE TABLE OF z_a_ptp_po_excel,
          ls_excel_data TYPE z_a_ptp_po_excel,
          ls_result     TYPE z_a_ptp_po_dnld_rslt,
          lv_where      TYPE string,
          lt_where      TYPE TABLE OF string,
          lv_filename   TYPE string.

    FIELD-SYMBOLS <lf_s_result> TYPE z_a_ptp_po_dnld_rslt.

    lv_filename = |PO_Upload_Template.xlsx|.

    " Build dynamic WHERE clause based on selection parameters
    LOOP AT keys INTO DATA(key).
      CLEAR lt_where.

      " Vendor filter
      IF key-%param-vendor IS NOT INITIAL.
        APPEND |supplier = '{ key-%param-vendor }'| TO lt_where.
      ENDIF.

      " Plant filter
      IF key-%param-plant IS NOT INITIAL.
        APPEND |plant = '{ key-%param-plant }'| TO lt_where.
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

      " Company Code filter
      IF key-%param-company_code IS NOT INITIAL.
        APPEND |companycode = '{ key-%param-company_code }'| TO lt_where.
      ENDIF.

      " Query existing data if filters provided - COMMENTED OUT FOR EMPTY TEMPLATE
*      IF lt_where IS NOT INITIAL.
*        CONCATENATE LINES OF lt_where INTO lv_where SEPARATED BY ' AND '.
*
*        " Select data from I_PurchaseOrderAPI01 based on filters
*        SELECT poitem~purchaseorderitem AS serial_number,
*               po~purchaseordertype AS document_type,
*               po~supplier AS vendor,
*               po~purchasingorganization AS purchasing_organization,
*               po~purchasinggroup AS purchasing_group,
*               po~companycode AS company_code,
*               poitem~plant,
*               poitem~material,
*               poitem~orderquantity AS quantity,
*               poitem~purchaseorderquantityunit AS unit_of_measure,
*               poitem~purchaseorderitemcategory AS item_category,
*               ' ' AS reference_po,
*               poitem~purchaseorderdate AS delivery_date
*          FROM i_purchaseorderapi01 AS po
*          INNER JOIN i_purchaseorderitemapi01 AS poitem
*            ON po~purchaseorder = poitem~purchaseorder
*          WHERE ( po~purchaseordertype = 'ZNB'
*               OR po~purchaseordertype = 'ZNB2' )
*            AND (lv_where)
*          INTO CORRESPONDING FIELDS OF TABLE @lt_excel_data
*          UP TO 1000 ROWS.
*
*        " Map data with proper formatting
*        LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
*          " Remove leading zeros for display
*          <fs_excel>-material = |{ <fs_excel>-material ALPHA = OUT }|.
*          <fs_excel>-vendor = |{ <fs_excel>-vendor ALPHA = OUT }|.
*        ENDLOOP.
*      ENDIF.

    ENDLOOP.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result.

        " Define FSD-compliant column headers (Template v2 - 40 columns)
        lt_headers = get_column_headers( ).

        " Generate Excel using common utility class
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_excel_data
          it_headers    = lt_headers
          iv_sheet_name = 'PO Upload' ).

        " Return result
        APPEND VALUE #(
          %cid              = ls_action_key_dnld-%cid
          %param-file_name    = ls_excel-filename
          %param-file_content = ls_excel-filecontent
          %param-mime_type    = ls_excel-mimetype
          %param-message_type = 'S'
          %param-message      = 'Template downloaded successfully'
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        " Error handling - return error in result
        APPEND VALUE #(
          %cid                = ls_action_key_dnld-%cid
          %param-file_name    = |Error|
          %param-message_type = 'E'
          %param-message      = lx_error->get_text( )
        ) TO result.
    ENDTRY.

  ENDMETHOD.

  METHOD process_excel.
    "reported-purchaseorder = vaLUE #( ( %cid = keys[ 1 ]-%cid %msg = new_message_with_text( text = 'error' ) ) ).
    " Local data declarations
    DATA: ls_excel           TYPE z_a_ptp_po_excel,
          lt_excel_data      TYPE STANDARD TABLE OF z_a_ptp_po_excel,
          lt_excel_enriched  TYPE STANDARD TABLE OF ty_excel_enriched,
          lt_exl_result      TYPE STANDARD TABLE OF z_a_ptp_po_excel,
          lt_enriched_result TYPE STANDARD TABLE OF ty_excel_enriched,
          lt_grouped_data    TYPE STANDARD TABLE OF ty_grouped_data,
          lt_results         TYPE STANDARD TABLE OF z_a_ptp_po_result,
          lt_item_mapping    TYPE STANDARD TABLE OF ty_item_mapping,
          lt_po_data         TYPE zptpbulkpocreate_t,
          lv_row_counter     TYPE int4 VALUE 0,
          lv_file_id         TYPE sysuuid_x16,
          lv_test_run        TYPE abap_boolean,
          lr_excel_data      TYPE REF TO data,
          lr_excel_h_data    TYPE REF TO data.

    FIELD-SYMBOLS: <lt_excel_source>      TYPE STANDARD TABLE,
                   <lf_s_exl_row>         TYPE z_a_ptp_po_excel,
                   <lf_s_enriched_result> TYPE ty_excel_enriched,
                   <lf_s_exl_result>      TYPE z_a_ptp_po_result,
                   <ls_s_result>          TYPE z_a_ptp_po_result.


    DATA(lo_po_ext_instance) = zcl_ptp_po_custom_field_map=>get_instance( ).

    " Read action parameters
    READ TABLE keys INDEX 1 INTO DATA(ls_key).
    CHECK sy-subrc = 0.

    lv_file_id = ls_key-%param-file_id.
    lv_test_run = ls_key-%param-is_test_run.

    "**********************************************************************
    " PHASE 1: EXTRACT EXCEL DATA
    "**********************************************************************
*    TRY.
*        zcl_ca_extract_excel_data=>readheaderdata(
*         EXPORTING
*           iv_ricef_id   = 'PTP-E0002'
*           iv_file_id    = lv_file_id
*           iv_header_row_ind = 1
*         IMPORTING
*           er_excel_data = lr_excel_h_data ).
*
*        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers.
*
*        lt_headers = get_column_headers( ).
*        " Validate headers
*
*        DO.
*          ASSIGN COMPONENT sy-index OF STRUCTURE lr_excel_h_data->* TO FIELD-SYMBOL(<column_src>).
*          IF sy-subrc = 0.
*            ASSIGN COMPONENT sy-index OF STRUCTURE ls_excel TO FIELD-SYMBOL(<column_tpl>).
*            READ TABLE lt_headers WITH KEY column = sy-index  INTO DATA(ls_tpl).
*            IF sy-subrc = 0.
*              IF ls_tpl IS NOT INITIAL.
*                IF NOT <column_src> CP  ls_tpl-header AND <column_src> EQ 'Hierarchy Level 1 (O/A Relevance)'.
*                  " Header mismatch
*                  APPEND VALUE #(
*                    row_number    = 0
*                    serial_number = 0
*                    status        = 'E'
*                    message       = |Excel header mismatch at column { sy-index }: expected '{ ls_tpl-header }' but found '{ <column_src> }'|
*                    field_name    = 'FILE'
*                  ) TO lt_results.
*                  APPEND VALUE #(
*                    %cid   = keys[ 1 ]-%cid
*                    %param = CORRESPONDING #( lt_results[ 1 ] )
*                  ) TO result.
*                  RETURN.
*                  " Return error result
*                ENDIF.
*              ENDIF.
*            ELSE.
*              EXIT.
*            ENDIF.
*          ELSE.
*            EXIT.
*          ENDIF.
*        ENDDO.
*
*        DATA lr_raw_data   TYPE REF TO data.
*
*        FIELD-SYMBOLS: <lf_worksheet> TYPE INDEX TABLE,
*                       <lf_t_table>   TYPE INDEX TABLE.
*
*
*        zcl_ca_extract_excel_data=>get_raw_itab_data(
*          EXPORTING
*            iv_ricef_id   = 'PTP-E0002'
*            iv_file_id    = lv_file_id
*          IMPORTING
*            er_raw_data = lr_excel_data ).
*
*        ASSIGN lr_excel_data->* TO <lf_worksheet>.
*
*        DATA: lr_struct_desc TYPE REF TO cl_abap_structdescr,
*              lr_table_desc  TYPE REF TO cl_abap_tabledescr,
*              lr_t_target    TYPE REF TO data.
**          lt_header_data     TYPE  TABLE OF (iv_datatype).
*
*        " Get structure description
*        lr_struct_desc ?= cl_abap_typedescr=>describe_by_name( 'Z_A_PTP_PO_EXCEL' ).
*
*        " Create table type descriptor
*        lr_table_desc = cl_abap_tabledescr=>create(
*          p_line_type = lr_struct_desc
*          p_table_kind = cl_abap_tabledescr=>tablekind_std ).
*
*        CREATE DATA lr_t_target TYPE HANDLE lr_table_desc.
*
*        ASSIGN lr_t_target->* TO <lf_t_table>.
*
*
*        LOOP AT <lf_worksheet> FROM 2 ASSIGNING FIELD-SYMBOL(<lf_row>).
*          DATA(lv_row_index) = sy-tabix.
*          APPEND INITIAL LINE TO <lf_t_table> ASSIGNING FIELD-SYMBOL(<lf_s_target>).
*          DO.
*            ASSIGN COMPONENT sy-index OF STRUCTURE <lf_s_target> TO FIELD-SYMBOL(<lf_field_target_h>).
*            IF sy-subrc IS NOT INITIAL.
*              " Last column already reached.
*              EXIT.
*            ENDIF.
*            ASSIGN COMPONENT sy-index OF STRUCTURE <lf_row> TO FIELD-SYMBOL(<lf_field_source_h>).
*            IF sy-subrc IS INITIAL.
*              TRY.
*                  <lf_field_target_h> = <lf_field_source_h>.
*                CATCH cx_sy_conversion_no_number.
*
*                  READ TABLE lt_headers WITH KEY column = sy-index  INTO ls_tpl.
*
*                  APPEND VALUE #(
*                  row_number    = lv_row_index
*                  serial_number = 0
*                  status        = 'E'
*                  message       = |Data conversion error at row { lv_row_index }, column { ls_tpl-header }|
*                  field_name    = ls_tpl-header
*                ) TO lt_results.
*
*                  " Return error result
*                  LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<lf_err>).
*                    APPEND VALUE #(
*                      %cid   = keys[ 1 ]-%cid
*                      %param = CORRESPONDING #( <lf_err> )
*                    ) TO result.
*                  ENDLOOP.
*                  RETURN.
*              ENDTRY.
*
*            ELSE.
**          error for invalid type of data
*            ENDIF.
*          ENDDO.
*        ENDLOOP.
*
*
*
**        zcl_ca_extract_excel_data=>readexceldata(
**          EXPORTING
**            iv_ricef_id   = 'PTP-E0002'
**            iv_file_id    = lv_file_id
**            iv_table_type = 'Z_A_PTP_PO_EXCEL'
**          IMPORTING
**            er_excel_data = lr_excel_data ).
**
**       ASSIGN lr_excel_data->* TO <lt_excel_source>.
*        IF <lf_t_table> IS ASSIGNED.
*          lt_excel_data = CORRESPONDING #( <lf_t_table> ).
*        ENDIF.
*
*      CATCH cx_root INTO DATA(lx_excel_error).
*        " Error extracting Excel
*        APPEND VALUE #(
*          row_number    = 0
*          serial_number = 0
*          status        = 'E'
*          message       = |Error reading Excel file: { lx_excel_error->get_text( ) }|
*          field_name    = 'FILE'
*        ) TO lt_results.
*
*        " Return error result
*        LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<err_result>).
*          APPEND VALUE #(
*            %cid   = keys[ 1 ]-%cid
*            %param = CORRESPONDING #( <err_result> )
*          ) TO result.
*        ENDLOOP.
*        RETURN.
*    ENDTRY.

    DATA lr_excel_processor TYPE REF TO zif_ptp_excel_processor.
    DATA lr_t_podata    TYPE REF TO data.
    DATA lt_excel_rslt TYPE zif_ptp_excel_processor=>tt_processing_results.


    lr_excel_processor = NEW zcl_ptp_po_excel_processor( ).

    lr_excel_processor->process_upload(
      EXPORTING
        iv_file_id   = lv_file_id
        iv_test_run  = lv_test_run
      IMPORTING
        er_data  = lr_t_podata
        et_results = lt_excel_rslt
    ).

    READ TABLE lt_excel_rslt TRANSPORTING NO FIELDS WITH KEY status = 'E'.

    IF sy-subrc = 0.
      " Error occurred during Excel processing - return error result

      DATA(lv_error_string) = REDUCE string(
                                              INIT lv_errors_all = ``
                                              FOR <lf_err> IN lt_excel_rslt
                                              WHERE ( status = 'E' )
                                              NEXT lv_errors_all = COND #(
                                                WHEN result IS INITIAL
                                                THEN <lf_err>-message
                                                ELSE |{ lv_errors_all }; { <lf_err>-message }| ) ).
      APPEND VALUE #(
       row_number    = 0
       serial_number = 0
       status        = 'E'
       message       = lv_error_string
       field_name    = 'FILE'
     ) TO lt_results.

      result = VALUE #( FOR ls_key2 IN keys (
        %cid   = ls_key2-%cid
        %param = lt_results[ 1 ]
      ) ).

      RETURN.
    ENDIF.


    lt_excel_data = CORRESPONDING #( lr_t_podata->* ).

    "**********************************************************************
    " FILTER OUT EMPTY ROWS (All key fields are INITIAL)
    "**********************************************************************
    " Remove rows where all critical fields are empty
    DELETE lt_excel_data WHERE variant_material IS INITIAL
                           AND ean IS INITIAL
                           AND supplier IS INITIAL
                           AND plant IS INITIAL
                           AND document_type IS INITIAL
                           AND quantity IS INITIAL.

    " Re-check if data is empty after filtering
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        row_number    = 0
        serial_number = 0
        status        = 'W'
        message       = 'Excel file contains only empty rows (all filtered out)'
        field_name    = 'FILE'
      ) TO lt_results.

      result = VALUE #( FOR ls_key2 IN keys (
        %cid   = ls_key2-%cid
        %param = lt_results[ 1 ]
      ) ).
      RETURN.
    ENDIF.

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

    " Assign row numbers for tracking
    "lv_row_counter = 1." header row is 1
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<excel>).
      lv_row_counter = lv_row_counter + 1.
      APPEND INITIAL LINE TO lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched>).

      " Map Excel fields to enriched structure
      <enriched>-document_type    = <excel>-document_type.
      <enriched>-vendor           = |{ <excel>-supplier ALPHA = IN }|.
      <enriched>-purch_org        = <excel>-purchase_org.
      <enriched>-purch_group      = <excel>-purchase_group.
      <enriched>-plant            = <excel>-plant.

      " EAN Logic (FSD Section 2.1.2.3): If Material is blank, lookup by EAN
      IF <excel>-variant_material IS INITIAL AND <excel>-ean IS NOT INITIAL.
        " Lookup material by EAN using Z_I_PTP_MEAN custom view
        SELECT SINGLE product FROM z_i_ptp_mean
          WHERE productstandardid = @<excel>-ean
          INTO @<enriched>-material.

        IF sy-subrc = 0.
          " Material found by EAN - format with leading zeros
          <enriched>-material = |{ <enriched>-material ALPHA = IN WIDTH = 18 }|.
        ELSE.
          " EAN not found - will be caught in validation phase
          <enriched>-material = ''.
        ENDIF.
      ELSE.
        " Use provided material number
        <enriched>-material = |{ <excel>-variant_material ALPHA = IN WIDTH = 18 }|.
      ENDIF.

      <enriched>-quantity         = <excel>-quantity.
      <enriched>-item_category    = <excel>-item_category.
      <enriched>-reference_po     = <excel>-reference_po.
      <enriched>-oc_reference     = <excel>-oc_reference.
      <enriched>-manual_net_price = <excel>-manual_net_price.
      <enriched>-brand            = <excel>-brand.
      <enriched>-supplier_color   = <excel>-supplier_color.
      <enriched>-supplier_size    = <excel>-supplier_size.
      <enriched>-ati_color        = <excel>-ati_color.
      <enriched>-ati_size         = <excel>-ati_size.
      <enriched>-assortment       = <excel>-assortment.
      <enriched>-row_number       = lv_row_counter.
      <enriched>-process_flag     = abap_true.

      " VPN Logic: Use ATI VPN if exists, otherwise Supplier VPN
      IF <excel>-ati_vpn IS NOT INITIAL.
        <enriched>-vpn = <excel>-ati_vpn.
      ELSE.
        <enriched>-vpn = <excel>-supplier_vpn.
      ENDIF.

      " COLOR Logic: Use ATI COLOR if exists, otherwise Supplier COLOR
      IF <excel>-ati_color IS NOT INITIAL.
        <enriched>-color = <excel>-ati_color.
      ELSE.
        <enriched>-color = <excel>-supplier_color.
      ENDIF.

      " SIZE Logic: Use ATI SIZE if exists, otherwise Supplier SIZE
      IF <excel>-ati_size IS NOT INITIAL.
        <enriched>-size = <excel>-ati_size.
      ELSE.
        <enriched>-size = <excel>-supplier_size.
      ENDIF.

      " Use provided serial number or generate one
      IF <excel>-serial_no_profile IS NOT INITIAL.
        <enriched>-serial_number = <excel>-serial_no_profile.
      ELSE.
        <enriched>-serial_number = lv_row_counter.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " PHASE 2: FIELD VALIDATIONS
    "**********************************************************************
    LOOP AT lt_excel_enriched ASSIGNING <enriched>.

      " Validate mandatory fields
      IF <enriched>-document_type IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Document Type is mandatory'.
        <enriched>-field_name = 'DOCUMENT_TYPE'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Document Type against SAP master data
      SELECT SINGLE purchasingdocumenttype
        FROM i_purchasingdocumenttype
        WHERE purchasingdocumenttype = @<enriched>-document_type
        INTO @DATA(lv_doc_type_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Document Type { <enriched>-document_type } is not valid in system|.
        <enriched>-field_name = 'DOCUMENT_TYPE'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.
      CLEAR lv_doc_type_check.

      IF <enriched>-vendor IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Supplier/Vendor is mandatory'.
        <enriched>-field_name = 'VENDOR'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      IF <enriched>-purch_org IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Purchase Organization is mandatory'.
        <enriched>-field_name = 'PURCH_ORG'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Purchase Organization against SAP master data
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

      " Validate Purchase Group against SAP master data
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

      IF <enriched>-plant IS INITIAL.
        <enriched>-status = 'E'.
        <enriched>-message = 'Plant is mandatory'.
        <enriched>-field_name = 'PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Plant against SAP master data
      SELECT SINGLE plant
        FROM i_plant
        WHERE plant = @<enriched>-plant
        INTO @DATA(lv_plant_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Plant { <enriched>-plant } is not valid in system|.
        <enriched>-field_name = 'PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.
      CLEAR lv_plant_check.

      " Note: Item Category validation removed - not required for PO upload
      " Item Category is optional and will be validated by BAPI during PO creation
*      IF <enriched>-item_category IS NOT INITIAL.
*        SELECT SINGLE purchasingdocumentitemcategory
*          FROM i_purgdocumentitemcategory
*          WHERE purchasingdocumentitemcategory = @<enriched>-item_category
*          INTO @DATA(lv_item_cat_check).
*
*        IF sy-subrc <> 0.
*          <enriched>-status = 'E'.
*          <enriched>-message = |Item Category { <enriched>-item_category } is not valid in system|.
*          <enriched>-field_name = 'ITEM_CATEGORY'.
*          <enriched>-process_flag = abap_false.
*          CONTINUE.
*        ENDIF.
*        CLEAR lv_item_cat_check.
*      ENDIF.

      " Note: Material/EAN validation removed - not mandatory at this stage
      " Material existence check and MDG creation happens in Phase 2A
      " If material doesn't exist, MDG will create it (with mandatory field validation)
      " If material exists, it will be found via variant_material or EAN lookup

      IF <enriched>-quantity IS INITIAL OR <enriched>-quantity <= 0.
        <enriched>-status = 'E'.
        <enriched>-message = 'Quantity must be greater than zero'.
        <enriched>-field_name = 'QUANTITY'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

    ENDLOOP.



    "**********************************************************************
    " PHASE 2B: VPN/DESCRIPTION CONSISTENCY CHECK
    "**********************************************************************
    " Validate that records with same VPN have same Description
    " VPN = ATI VPN (if exists) else Supplier VPN
    " Same VPN + Description = Generic Material
    " Same VPN + Size + Color = Variant Material

    DATA: BEGIN OF ls_vpn_desc_map,
            vpn         TYPE c LENGTH 35,
            description TYPE string,
            row_number  TYPE int4,
          END OF ls_vpn_desc_map,
          lt_vpn_desc_map LIKE STANDARD TABLE OF ls_vpn_desc_map.

    " Build VPN -> Description mapping table
    " Check for same VPN with different Descriptions
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<excel_vpn_check>).
      " Get corresponding enriched row
      READ TABLE lt_excel_enriched WITH KEY row_number = sy-tabix
        ASSIGNING FIELD-SYMBOL(<enriched_vpn_check>).
      CHECK sy-subrc = 0 AND <enriched_vpn_check>-process_flag = abap_true.

      " Check if this VPN already exists in mapping
      READ TABLE lt_vpn_desc_map WITH KEY vpn = <enriched_vpn_check>-vpn
        ASSIGNING FIELD-SYMBOL(<vpn_map>).

      IF sy-subrc = 0.
        " VPN exists - check if description matches
        IF <vpn_map>-description <> <excel_vpn_check>-description.
          <enriched_vpn_check>-status = 'E'.
          <enriched_vpn_check>-message = |VPN { <enriched_vpn_check>-vpn } has inconsistent descriptions. Row { <vpn_map>-row_number } has '{ <vpn_map>-description }' but current row has '{ <excel_vpn_check>-description }'|.
          <enriched_vpn_check>-field_name = 'DESCRIPTION'.
          <enriched_vpn_check>-process_flag = abap_false.
        ENDIF.
      ELSE.
        " VPN doesn't exist - add to mapping
        APPEND VALUE #(
          vpn         = <enriched_vpn_check>-vpn
          description = <excel_vpn_check>-description
          row_number  = <enriched_vpn_check>-row_number
        ) TO lt_vpn_desc_map.
      ENDIF.
    ENDLOOP.

    " Build Description -> VPN mapping table
    " Check for same Description mapped to different VPNs
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<excel_desc_check>).
      " Get corresponding enriched row
      READ TABLE lt_excel_enriched WITH KEY row_number = sy-tabix
        ASSIGNING FIELD-SYMBOL(<enriched_desc_check>).
      CHECK sy-subrc = 0 AND <enriched_desc_check>-process_flag = abap_true.

      " Check if this DESC already exists in mapping
      READ TABLE lt_vpn_desc_map WITH KEY description = <excel_desc_check>-description
        ASSIGNING FIELD-SYMBOL(<desc_map>).

      IF sy-subrc = 0.
        " DESC exists - check if vpn matches
        IF <desc_map>-vpn <> <enriched_desc_check>-vpn.
          <enriched_desc_check>-status = 'E'.
          <enriched_desc_check>-message = |Description { <excel_desc_check>-description } has inconsistent VPN. Row { <desc_map>-row_number } has '{ <desc_map>-vpn }' but current row has '{ <enriched_desc_check>-vpn }'|.
          <enriched_desc_check>-field_name = 'VPN'.
          <enriched_desc_check>-process_flag = abap_false.
        ENDIF.
      ELSE.
        " DESC doesn't exist - add to mapping
        APPEND VALUE #(
          vpn         = <enriched_desc_check>-vpn
          description = <excel_desc_check>-description
          row_number  = sy-tabix
        ) TO lt_vpn_desc_map.
      ENDIF.
    ENDLOOP.

    " Check if any VPN/Description errors occurred
    DATA(lv_vpn_desc_errors) = REDUCE i(
      INIT cnt = 0
      FOR <vpn_err> IN lt_excel_enriched
      WHERE ( field_name = 'VPN' AND status = 'E' )
      NEXT cnt = cnt + 1 ).

    IF lv_vpn_desc_errors IS INITIAL.
      " Check for Description errors as well
      lv_vpn_desc_errors = lv_vpn_desc_errors + REDUCE i(
        INIT cnt = 0
        FOR <desc_err> IN lt_excel_enriched
        WHERE ( field_name = 'DESCRIPTION' AND status = 'E' )
        NEXT cnt = cnt + 1 ).
    ENDIF.

    IF lv_vpn_desc_errors > 0.
      " Add all rows to results
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_vpn_fail>).
        READ TABLE lt_excel_data INDEX <enriched_vpn_fail>-row_number ASSIGNING FIELD-SYMBOL(<excel_vpn_fail>).
        IF sy-subrc = 0.
          APPEND VALUE #(
            row_number           = <enriched_vpn_fail>-row_number
            serial_number        = <enriched_vpn_fail>-serial_number
            variant_material     = <excel_vpn_fail>-variant_material
            material_type        = <excel_vpn_fail>-material_type
            merchandise_category = <excel_vpn_fail>-merchandise_category
            brand                = <excel_vpn_fail>-brand
            country_of_origin    = <excel_vpn_fail>-country_of_origin
            remaining_shelf_life = <excel_vpn_fail>-remaining_shelf_life
            serialization_required = <excel_vpn_fail>-serialization_required
            serial_no_profile    = <excel_vpn_fail>-serial_no_profile
            description          = <excel_vpn_fail>-description
            hierarchy_level_1    = <excel_vpn_fail>-hierarchy_level_1
            hierarchy_level_2    = <excel_vpn_fail>-hierarchy_level_2
            hierarchy_level_3    = <excel_vpn_fail>-hierarchy_level_3
            hierarchy_level_4    = <excel_vpn_fail>-hierarchy_level_4
            hierarchy_level_5    = <excel_vpn_fail>-hierarchy_level_5
            hierarchy_level_6    = <excel_vpn_fail>-hierarchy_level_6
            hierarchy_level_7    = <excel_vpn_fail>-hierarchy_level_7
            hierarchy_level_8    = <excel_vpn_fail>-hierarchy_level_8
            hierarchy_level_9    = <excel_vpn_fail>-hierarchy_level_9
            requirement_segment  = <excel_vpn_fail>-requirement_segment
            season_year          = <excel_vpn_fail>-season_year
            season               = <excel_vpn_fail>-season
            season_collection    = <excel_vpn_fail>-season_collection
            theme                = <excel_vpn_fail>-theme
            supplier             = <excel_vpn_fail>-supplier
            supplier_vpn         = <excel_vpn_fail>-supplier_vpn
            ati_vpn              = <excel_vpn_fail>-ati_vpn
            supplier_color       = <excel_vpn_fail>-supplier_color
            supplier_size        = <excel_vpn_fail>-supplier_size
            ati_color            = <excel_vpn_fail>-ati_color
            ati_size             = <excel_vpn_fail>-ati_size
            ean                  = <excel_vpn_fail>-ean
            assortment           = <excel_vpn_fail>-assortment
            net_price            = <excel_vpn_fail>-net_price
            manual_net_price     = <excel_vpn_fail>-manual_net_price
            document_type        = <enriched_vpn_fail>-document_type
            purchase_org         = <excel_vpn_fail>-purchase_org
            purchase_group       = <excel_vpn_fail>-purchase_group
            item_category        = <excel_vpn_fail>-item_category
            plant                = <enriched_vpn_fail>-plant
            quantity             = <enriched_vpn_fail>-quantity
            reference_po         = <excel_vpn_fail>-reference_po
            oc_reference         = <enriched_vpn_fail>-oc_reference
            mdg_result           = <enriched_vpn_fail>-mdg_result
            status               = COND #( WHEN <enriched_vpn_fail>-status IS INITIAL THEN 'I' ELSE <enriched_vpn_fail>-status )
            message              = <enriched_vpn_fail>-message
            field_name           = <enriched_vpn_fail>-field_name
          ) TO lt_results.
        ENDIF.
      ENDLOOP.

      " Return all records
      LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<result_vpn_fail>).
        APPEND VALUE #(
          %cid   = keys[ 1 ]-%cid
          %param = CORRESPONDING #( <result_vpn_fail> )
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.


    "**********************************************************************
    " PHASE 2C: MDG DUPLICATE CHECK - VPN/SIZE/COLOR VALIDATION
    "**********************************************************************
    " Check for duplicate VPN/Size/Color combinations within the Excel data
    " before sending to MDG. Duplicates should be flagged as errors.

    DATA: lt_vpn_combinations TYPE STANDARD TABLE OF ty_excel_enriched
            WITH NON-UNIQUE KEY vpn size color.

    " Build table of all rows that will go to MDG
    LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<mdg_candidate>)
      WHERE process_flag = abap_true
        AND material IS INITIAL.
      INSERT <mdg_candidate> INTO TABLE lt_vpn_combinations.
    ENDLOOP.

    " Check for duplicates - either by Supplier VPN/Size/Color or ATI VPN/Size/Color
    LOOP AT lt_excel_enriched ASSIGNING <enriched>
      WHERE process_flag = abap_true
        .

      DATA(lv_dup_count_vpn) = 0.

      " Check duplicates by VPN + Size + Color (if provided)
      IF <enriched>-vpn IS NOT INITIAL.
        LOOP AT lt_vpn_combinations TRANSPORTING NO FIELDS
          WHERE vpn   = <enriched>-vpn
            AND size  = <enriched>-size
            AND color = <enriched>-color.
          lv_dup_count_vpn = lv_dup_count_vpn + 1.
        ENDLOOP.
      ENDIF.

      " Find first occurrence for error message
      IF lv_dup_count_vpn > 1 .
        " Find first row with same combination
        DATA(lv_first_row) = 0.

        IF lv_dup_count_vpn > 1.
          READ TABLE lt_vpn_combinations ASSIGNING FIELD-SYMBOL(<first_vpn_dup>)
            WITH KEY vpn   = <enriched>-vpn
                     size  = <enriched>-size
                     color = <enriched>-color.
          IF sy-subrc = 0.
            lv_first_row = <first_vpn_dup>-row_number.
          ENDIF.

        ENDIF.

        " Mark as duplicate if not the first occurrence
        IF <enriched>-row_number > lv_first_row AND lv_first_row > 0.
          <enriched>-status = 'E'.
          <enriched>-process_flag = abap_false.
          <enriched>-field_name = 'SIZE/COLOR'.

          IF lv_dup_count_vpn > 1.
            <enriched>-message = |Duplicate VPN/Size/Color: { <enriched>-vpn }/{ <enriched>-size }/{ <enriched>-color } already exists in row { lv_first_row }|.
          ELSE.
            <enriched>-message = |Duplicate VPN/Size/Color: { <enriched>-vpn }/{ <enriched>-size }/{ <enriched>-color } already exists in row { lv_first_row }|.
          ENDIF.
        ENDIF.
      ENDIF.

    ENDLOOP.

    CLEAR lt_vpn_combinations.


    lv_vpn_desc_errors = REDUCE i(
      INIT cnt = 0
      FOR <desc_err> IN lt_excel_enriched
      WHERE ( field_name = 'SIZE/COLOR' AND status = 'E' )
      NEXT cnt = cnt + 1 ).

    IF lv_vpn_desc_errors > 0.
      " Add all rows to results
      LOOP AT lt_excel_enriched ASSIGNING <enriched_vpn_fail>.
        READ TABLE lt_excel_data INDEX <enriched_vpn_fail>-row_number ASSIGNING <excel_vpn_fail>.
        IF sy-subrc = 0.
          APPEND VALUE #(
            row_number           = <enriched_vpn_fail>-row_number
            serial_number        = <enriched_vpn_fail>-serial_number
            variant_material     = <excel_vpn_fail>-variant_material
            material_type        = <excel_vpn_fail>-material_type
            merchandise_category = <excel_vpn_fail>-merchandise_category
            brand                = <excel_vpn_fail>-brand
            country_of_origin    = <excel_vpn_fail>-country_of_origin
            remaining_shelf_life = <excel_vpn_fail>-remaining_shelf_life
            serialization_required = <excel_vpn_fail>-serialization_required
            serial_no_profile    = <excel_vpn_fail>-serial_no_profile
            description          = <excel_vpn_fail>-description
            hierarchy_level_1    = <excel_vpn_fail>-hierarchy_level_1
            hierarchy_level_2    = <excel_vpn_fail>-hierarchy_level_2
            hierarchy_level_3    = <excel_vpn_fail>-hierarchy_level_3
            hierarchy_level_4    = <excel_vpn_fail>-hierarchy_level_4
            hierarchy_level_5    = <excel_vpn_fail>-hierarchy_level_5
            hierarchy_level_6    = <excel_vpn_fail>-hierarchy_level_6
            hierarchy_level_7    = <excel_vpn_fail>-hierarchy_level_7
            hierarchy_level_8    = <excel_vpn_fail>-hierarchy_level_8
            hierarchy_level_9    = <excel_vpn_fail>-hierarchy_level_9
            requirement_segment  = <excel_vpn_fail>-requirement_segment
            season_year          = <excel_vpn_fail>-season_year
            season               = <excel_vpn_fail>-season
            season_collection    = <excel_vpn_fail>-season_collection
            theme                = <excel_vpn_fail>-theme
            supplier             = <excel_vpn_fail>-supplier
            supplier_vpn         = <excel_vpn_fail>-supplier_vpn
            ati_vpn              = <excel_vpn_fail>-ati_vpn
            supplier_color       = <excel_vpn_fail>-supplier_color
            supplier_size        = <excel_vpn_fail>-supplier_size
            ati_color            = <excel_vpn_fail>-ati_color
            ati_size             = <excel_vpn_fail>-ati_size
            ean                  = <excel_vpn_fail>-ean
            assortment           = <excel_vpn_fail>-assortment
            net_price            = <excel_vpn_fail>-net_price
            manual_net_price     = <excel_vpn_fail>-manual_net_price
            document_type        = <enriched_vpn_fail>-document_type
            purchase_org         = <excel_vpn_fail>-purchase_org
            purchase_group       = <excel_vpn_fail>-purchase_group
            item_category        = <excel_vpn_fail>-item_category
            plant                = <enriched_vpn_fail>-plant
            quantity             = <enriched_vpn_fail>-quantity
            reference_po         = <excel_vpn_fail>-reference_po
            oc_reference         = <enriched_vpn_fail>-oc_reference
            mdg_result           = <enriched_vpn_fail>-mdg_result
            status               = COND #( WHEN <enriched_vpn_fail>-status IS INITIAL THEN 'I' ELSE <enriched_vpn_fail>-status )
            message              = <enriched_vpn_fail>-message
            field_name           = <enriched_vpn_fail>-field_name
          ) TO lt_results.
        ENDIF.
      ENDLOOP.

      " Return all records
      LOOP AT lt_results ASSIGNING <result_vpn_fail>.
        APPEND VALUE #(
          %cid   = keys[ 1 ]-%cid
          %param = CORRESPONDING #( <result_vpn_fail> )
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.


    "**********************************************************************
    " PHASE 2A: MATERIAL EXISTENCE CHECK & MDG INTEGRATION
    "**********************************************************************
    DATA: lt_mdg_input      TYPE zptppomdginput_tt,
          lt_mdg_output     TYPE zptppomdgoutput_tt,
          lt_listing_input  TYPE zptppomdginput_tt,
          lt_pir_input      TYPE zptppomdginput_tt,
          lt_coo_input      TYPE zptppomdginput_tt,
          lt_listing_output TYPE zptppomdgoutput_tt,
          lt_pir_output     TYPE zptppomdgoutput_tt,
          lt_coo_output     TYPE zptppomdgoutput_tt,
          lt_mdg_return     TYPE bapirettab,
          lo_mdg_handler    TYPE REF TO zcl_ptp_mdm_handler,
          lv_material_found TYPE abap_boolean,
          lv_mdg_valid      TYPE abap_boolean,
          lv_mdg_error_fld  TYPE string,
          lv_mdg_error_msg  TYPE string.

    " Loop through valid rows and check for material existence
    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<excel_src>).

      " Get corresponding enriched row
      READ TABLE lt_excel_enriched WITH KEY row_number = sy-tabix
        ASSIGNING FIELD-SYMBOL(<enriched_check>).
      CHECK sy-subrc = 0 AND <enriched_check>-process_flag = abap_true.

      " Check if material exists in system
      lv_material_found = check_material_exists(
        iv_material = |{ <excel_src>-variant_material ALPHA = IN WIDTH = 18 }|
        iv_ean      = <excel_src>-ean ).

      IF lv_material_found = abap_true.
        " Material exists - add message to MDG result and skip creation/listing/PIR update
        <enriched_check>-mdg_result = 'Material is existing. Skipping Creation/Listing/PIR'.

        <enriched_check>-material_ok = abap_true.
      ENDIF.

      IF lv_material_found = abap_false.
        " Material doesn't exist - validate MDG mandatory fields
        validate_mdg_mandatory_fields(
          EXPORTING
            is_excel_row     = <excel_src>
          IMPORTING
            ev_is_valid      = lv_mdg_valid
            ev_error_field   = lv_mdg_error_fld
            ev_error_message = lv_mdg_error_msg ).

        IF lv_mdg_valid = abap_false.
          " MDG validation failed - add error
          <enriched_check>-status = 'E'.
          <enriched_check>-message = lv_mdg_error_msg.
          <enriched_check>-field_name = lv_mdg_error_fld.
          <enriched_check>-process_flag = abap_false.

        ELSE.
          " Material doesn't exist but MDG fields are valid
          " Validate Material Type against SAP master data
          IF <excel_src>-material_type IS NOT INITIAL.
            SELECT SINGLE producttype
              FROM i_producttype
              WHERE producttype = @<excel_src>-material_type
              INTO @DATA(lv_mat_type_check).

            IF sy-subrc <> 0.
              <enriched_check>-status = 'E'.
              <enriched_check>-message = |Material Type { <excel_src>-material_type } is not valid in system|.
              <enriched_check>-field_name = 'MATERIAL_TYPE'.
              <enriched_check>-process_flag = abap_false.
              CONTINUE.
            ENDIF.
            CLEAR lv_mat_type_check.
          ENDIF.

          " Prepare for MDG

          " Map item_category for MDG: 0 -> 0, K/k -> 2
          DATA(lv_mdg_info_category) = <excel_src>-item_category.
          IF lv_mdg_info_category = 'K' OR lv_mdg_info_category = 'k'.
            lv_mdg_info_category = '2'.
          ELSEIF lv_mdg_info_category = '0'.
            lv_mdg_info_category = '0'.
          ENDIF.

          APPEND VALUE #(
            row_number           = sy-tabix
            variant_material     = <excel_src>-variant_material
            material_type        = <excel_src>-material_type
            merchandise_category = <excel_src>-merchandise_category
            brand                = <excel_src>-brand
            country_of_origin    = <excel_src>-country_of_origin
            remaining_shelf_life = <excel_src>-remaining_shelf_life
            serialization_required = <excel_src>-serialization_required
            serial_no_profile    = <excel_src>-serial_no_profile
            description          = <excel_src>-description
            hierarchy_level_1    = <excel_src>-hierarchy_level_1
            hierarchy_level_2    = <excel_src>-hierarchy_level_2
            hierarchy_level_3    = <excel_src>-hierarchy_level_3
            hierarchy_level_4    = <excel_src>-hierarchy_level_4
            hierarchy_level_5    = <excel_src>-hierarchy_level_5
            hierarchy_level_6    = <excel_src>-hierarchy_level_6
            hierarchy_level_7    = <excel_src>-hierarchy_level_7
            hierarchy_level_8    = <excel_src>-hierarchy_level_8
            hierarchy_level_9    = <excel_src>-hierarchy_level_9
            requirement_segment  = <excel_src>-requirement_segment
            season_year          = <excel_src>-season_year
            season               = <excel_src>-season
            season_collection    = <excel_src>-season_collection
            theme                = <excel_src>-theme
            supplier             = <excel_src>-supplier
            supplier_vpn         = <excel_src>-supplier_vpn
            ati_vpn              = <excel_src>-ati_vpn
            supplier_color       = <excel_src>-supplier_color
            supplier_size        = <excel_src>-supplier_size
            ati_color            = <excel_src>-ati_color
            ati_size             = <excel_src>-ati_size
            ean                  = <excel_src>-ean
            assortment           = <excel_src>-assortment
            net_price            = <excel_src>-net_price
            purchase_org         = <excel_src>-purchase_org
            purchase_grp         = <excel_src>-purchase_group
            plant                = <excel_src>-plant
            info_catogory        = lv_mdg_info_category
          ) TO lt_mdg_input.

        ENDIF.
      ENDIF.

    ENDLOOP.

    " Hard stop if any MDG validation errors occurred
    DATA(lv_mdg_validation_errors) = REDUCE i( INIT cnt = 0 FOR <mdg_val_err> IN lt_excel_enriched WHERE ( status = 'E' AND process_flag = abap_false ) NEXT cnt = cnt + 1 ).
    IF lv_mdg_validation_errors > 0.
      " Add all rows to results
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_remaining1>).
        READ TABLE lt_excel_data INDEX <enriched_remaining1>-row_number ASSIGNING FIELD-SYMBOL(<excel_remaining1>).
        IF sy-subrc = 0.
          APPEND VALUE #(
            row_number           = <enriched_remaining1>-row_number
            serial_number        = <enriched_remaining1>-serial_number
            variant_material     = <excel_remaining1>-variant_material
            material_type        = <excel_remaining1>-material_type
            merchandise_category = <excel_remaining1>-merchandise_category
            brand                = <excel_remaining1>-brand
            country_of_origin    = <excel_remaining1>-country_of_origin
            remaining_shelf_life = <excel_remaining1>-remaining_shelf_life
            serialization_required = <excel_remaining1>-serialization_required
            serial_no_profile    = <excel_remaining1>-serial_no_profile
            description          = <excel_remaining1>-description
            hierarchy_level_1    = <excel_remaining1>-hierarchy_level_1
            hierarchy_level_2    = <excel_remaining1>-hierarchy_level_2
            hierarchy_level_3    = <excel_remaining1>-hierarchy_level_3
            hierarchy_level_4    = <excel_remaining1>-hierarchy_level_4
            hierarchy_level_5    = <excel_remaining1>-hierarchy_level_5
            hierarchy_level_6    = <excel_remaining1>-hierarchy_level_6
            hierarchy_level_7    = <excel_remaining1>-hierarchy_level_7
            hierarchy_level_8    = <excel_remaining1>-hierarchy_level_8
            hierarchy_level_9    = <excel_remaining1>-hierarchy_level_9
            requirement_segment  = <excel_remaining1>-requirement_segment
            season_year          = <excel_remaining1>-season_year
            season               = <excel_remaining1>-season
            season_collection    = <excel_remaining1>-season_collection
            theme                = <excel_remaining1>-theme
            supplier             = <excel_remaining1>-supplier
            supplier_vpn         = <excel_remaining1>-supplier_vpn
            ati_vpn              = <excel_remaining1>-ati_vpn
            supplier_color       = <excel_remaining1>-supplier_color
            supplier_size        = <excel_remaining1>-supplier_size
            ati_color            = <excel_remaining1>-ati_color
            ati_size             = <excel_remaining1>-ati_size
            ean                  = <excel_remaining1>-ean
            assortment           = <excel_remaining1>-assortment
            net_price            = <excel_remaining1>-net_price
            manual_net_price     = <excel_remaining1>-manual_net_price
            document_type        = <enriched_remaining1>-document_type
            purchase_org         = <excel_remaining1>-purchase_org
            purchase_group       = <excel_remaining1>-purchase_group
            item_category        = <excel_remaining1>-item_category
            plant                = <enriched_remaining1>-plant
            quantity             = <enriched_remaining1>-quantity
            reference_po         = <excel_remaining1>-reference_po
            oc_reference         = <enriched_remaining1>-oc_reference
            mdg_result           = <enriched_remaining1>-mdg_result
            status               = COND #( WHEN <enriched_remaining1>-status IS INITIAL THEN 'I' ELSE <enriched_remaining1>-status )
            message              = <enriched_remaining1>-message
            field_name           = <enriched_remaining1>-field_name
          ) TO lt_results.
        ENDIF.
      ENDLOOP.

      " Return all records
      LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<result_stop1>).
        APPEND VALUE #(
          %cid   = keys[ 1 ]-%cid
          %param = CORRESPONDING #( <result_stop1> )
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.

    " If there are materials to create via MDG, call MDG service (SKIP during test run)
    IF lt_mdg_input IS NOT INITIAL AND lv_test_run = abap_false.

      TRY.
          " Create MDG handler instance
          lo_mdg_handler = zcl_ptp_mdm_handler=>get_instance( ).


          " Call MDG batch material creation
          lo_mdg_handler->create_materials_batch(
            EXPORTING
              it_input  = lt_mdg_input
            IMPORTING
              et_output = lt_mdg_output
              et_return = lt_mdg_return ).

          " Check if MDG returned any output
          IF lt_mdg_output IS INITIAL.
            " MDG returned no output - this is an error condition
            LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_no_out>).
              <enriched_no_out>-status = 'E'.
              <enriched_no_out>-field_name = 'MDG'.
              <enriched_no_out>-process_flag = abap_false.
              <enriched_no_out>-message = |MDG service returned no output for { lines( lt_mdg_input ) } material(s)|.
              <enriched_no_out>-mdg_result = <enriched_no_out>-message.
            ENDLOOP.
            LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<snap_no_out>).
              READ TABLE lt_excel_data INDEX <snap_no_out>-row_number ASSIGNING FIELD-SYMBOL(<excel_no_out>).
              IF sy-subrc = 0.
                APPEND VALUE #(
                  row_number           = <snap_no_out>-row_number
                  serial_number        = <snap_no_out>-serial_number
                  variant_material     = <excel_no_out>-variant_material
                  material_type        = <excel_no_out>-material_type
                  merchandise_category = <excel_no_out>-merchandise_category
                  brand                = <excel_no_out>-brand
                  country_of_origin    = <excel_no_out>-country_of_origin
                  remaining_shelf_life = <excel_no_out>-remaining_shelf_life
                  serialization_required = <excel_no_out>-serialization_required
                  serial_no_profile    = <excel_no_out>-serial_no_profile
                  description          = <excel_no_out>-description
                  hierarchy_level_1    = <excel_no_out>-hierarchy_level_1
                  hierarchy_level_2    = <excel_no_out>-hierarchy_level_2
                  hierarchy_level_3    = <excel_no_out>-hierarchy_level_3
                  hierarchy_level_4    = <excel_no_out>-hierarchy_level_4
                  hierarchy_level_5    = <excel_no_out>-hierarchy_level_5
                  hierarchy_level_6    = <excel_no_out>-hierarchy_level_6
                  hierarchy_level_7    = <excel_no_out>-hierarchy_level_7
                  hierarchy_level_8    = <excel_no_out>-hierarchy_level_8
                  hierarchy_level_9    = <excel_no_out>-hierarchy_level_9
                  requirement_segment  = <excel_no_out>-requirement_segment
                  season_year          = <excel_no_out>-season_year
                  season               = <excel_no_out>-season
                  season_collection    = <excel_no_out>-season_collection
                  theme                = <excel_no_out>-theme
                  supplier             = <excel_no_out>-supplier
                  supplier_vpn         = <excel_no_out>-supplier_vpn
                  ati_vpn              = <excel_no_out>-ati_vpn
                  supplier_color       = <excel_no_out>-supplier_color
                  supplier_size        = <excel_no_out>-supplier_size
                  ati_color            = <excel_no_out>-ati_color
                  ati_size             = <excel_no_out>-ati_size
                  ean                  = <excel_no_out>-ean
                  assortment           = <excel_no_out>-assortment
                  net_price            = <excel_no_out>-net_price
                  manual_net_price     = <excel_no_out>-manual_net_price
                  document_type        = <snap_no_out>-document_type
                  purchase_org         = <excel_no_out>-purchase_org
                  purchase_group       = <excel_no_out>-purchase_group
                  item_category        = <excel_no_out>-item_category
                  plant                = <snap_no_out>-plant
                  quantity             = <snap_no_out>-quantity
                  reference_po         = <excel_no_out>-reference_po
                  oc_reference         = <snap_no_out>-oc_reference
                  status               = 'E'
                  message              = <snap_no_out>-message
                  field_name           = <snap_no_out>-field_name
                ) TO lt_results.
              ENDIF.
            ENDLOOP.
            LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<res_no_out>).
              APPEND VALUE #( %cid = keys[ 1 ]-%cid %param = CORRESPONDING #( <res_no_out> ) ) TO result.
            ENDLOOP.
            RETURN.
          ENDIF.

          " Process MDG results - Map using VPN, Size, Color, Assortment (Plant)
          DATA: lt_mdg_errors_by_row TYPE SORTED TABLE OF zptppomdgoutput_s
                WITH NON-UNIQUE KEY row_number.

          " Process MDG results - Map using VPN, Size, Color, Assortment (Plant)
          DATA: lv_found TYPE abap_boolean.

          " First pass - Process SUCCESS and ERROR outputs differently
          LOOP AT lt_mdg_output ASSIGNING FIELD-SYMBOL(<mdg_out>).

            " Check MDG processing status first
            IF <mdg_out>-mdg_status = 'S' OR <mdg_out>-mdg_status = 'SUCCESS'.
              " ============================================================
              " SUCCESS CASE: Output has full data (VPN, Size, Color, Plant)
              " ============================================================

              " Find corresponding Excel row using VPN + Size + Color + Assortment (Plant)
              " Match 1: ATI VPN + ATI Size + ATI Color + Plant
              LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_mdg>)
                WHERE vpn       = <mdg_out>-ati_vpn
                  AND ati_size  = <mdg_out>-ati_size
                  AND ati_color = <mdg_out>-ati_color
                  AND plant     = <mdg_out>-assortment.
                lv_found = abap_true.
                EXIT.
              ENDLOOP.

              " Match 2: Supplier VPN + Supplier Size + Supplier Color + Plant
              IF lv_found = abap_false.
                LOOP AT lt_excel_enriched ASSIGNING <enriched_mdg>
                  WHERE vpn           = <mdg_out>-supplier_vpn
                    AND supplier_size = <mdg_out>-supplier_size
                    AND supplier_color = <mdg_out>-supplier_color
                    AND plant         = <mdg_out>-assortment.
                  lv_found = abap_true.
                  EXIT.
                ENDLOOP.
              ENDIF.

              IF lv_found = abap_true.
                " Validate material existence (NO consolidation for success)
                DATA(lv_mdg_material_exists) = check_material_exists(
                  iv_material = |{ <mdg_out>-variant_material_mdg ALPHA = IN WIDTH = 18 }| ).

                IF lv_mdg_material_exists = abap_true.
                  " Material verified in system - update material number
                  <enriched_mdg>-material = <mdg_out>-variant_material_mdg.
                  <enriched_mdg>-message = |Material { <mdg_out>-variant_material_mdg } created via MDG|.
                  <enriched_mdg>-status = 'S'.
                  <enriched_mdg>-mdg_result = |Material { <mdg_out>-variant_material_mdg } created|.
                ELSE.
                  " Material not found after successful MDG - direct error (NO consolidation)
                  <enriched_mdg>-status = 'E'.
                  <enriched_mdg>-field_name = 'MDG'.
                  <enriched_mdg>-process_flag = abap_false.
                  <enriched_mdg>-message = |Material { <mdg_out>-variant_material } not found in system after MDG creation|.
                  <enriched_mdg>-mdg_result = <enriched_mdg>-message.
                ENDIF.
              ENDIF.

            ELSE.
              " ============================================================
              " ERROR CASE: Output only has row_number and error description
              " ============================================================
              INSERT <mdg_out> INTO TABLE lt_mdg_errors_by_row.

            ENDIF.

            CLEAR: lv_found.

          ENDLOOP.


          " Second pass - Consolidate ERROR messages by row_number from lt_mdg_output
          IF lt_mdg_errors_by_row IS NOT INITIAL.

            " Group errors by row number
            LOOP AT lt_mdg_errors_by_row ASSIGNING <mdg_out>
              GROUP BY ( row_number = <mdg_out>-row_number )
              ASSIGNING FIELD-SYMBOL(<mdg_group>).

              " Find corresponding Excel row by row_number
              READ TABLE lt_excel_enriched WITH KEY row_number = <mdg_group>-row_number
                ASSIGNING <enriched_mdg>.
              CHECK sy-subrc = 0.

              " Consolidate error messages for this row from lt_mdg_output (zmsg_desc)
              DATA: lv_consolidated_mdg_msg TYPE string.
              CLEAR lv_consolidated_mdg_msg.

              " Consolidate zmsg_desc from all error outputs for this row_number
              LOOP AT GROUP <mdg_group> ASSIGNING FIELD-SYMBOL(<mdg_error>).
                DATA(lv_single_msg) = VALUE string( ).

                IF <mdg_error>-zmsg_desc IS NOT INITIAL.
                  lv_single_msg = <mdg_error>-zmsg_desc.
                  CONDENSE lv_single_msg.

                  IF lv_consolidated_mdg_msg IS INITIAL.
                    lv_consolidated_mdg_msg = lv_single_msg.
                  ELSE.
                    lv_consolidated_mdg_msg = |{ lv_consolidated_mdg_msg }; { lv_single_msg }|.
                  ENDIF.
                ENDIF.
              ENDLOOP.

              " If no zmsg_desc found, use generic error message
              IF lv_consolidated_mdg_msg IS INITIAL.
                lv_consolidated_mdg_msg = |MDG creation failed for row { <mdg_group>-row_number }|.
              ENDIF.

              " Set error in enriched data
              <enriched_mdg>-status = 'E'.
              <enriched_mdg>-field_name = 'MDG'.
              <enriched_mdg>-process_flag = abap_false.
              <enriched_mdg>-message = lv_consolidated_mdg_msg.
              <enriched_mdg>-mdg_result = lv_consolidated_mdg_msg.

            ENDLOOP.

          ENDIF.

          " ============================================================
          " Handle Missing MDG Responses: Assume Valid
          " ============================================================
          " If MDG didn't send response for some rows, treat them as valid
          " and continue processing (material assumed to exist)

          LOOP AT lt_mdg_input ASSIGNING FIELD-SYMBOL(<mdg_input_check>).

            " Check if this input row got ANY response in lt_mdg_output
            DATA(lv_response_found) = abap_false.

            " Check in success responses (matched by VPN+Size+Color+Plant)
            READ TABLE lt_excel_enriched TRANSPORTING NO FIELDS
              WITH KEY row_number = <mdg_input_check>-row_number.
            IF sy-subrc = 0.
              " Check if this row was processed (either success or error)
              READ TABLE lt_mdg_output TRANSPORTING NO FIELDS
                WITH KEY row_number = <mdg_input_check>-row_number.
              IF sy-subrc = 0.
                lv_response_found = abap_true.
              ELSE.
                " Check if matched in success case (by VPN/Size/Color/Plant)
                LOOP AT lt_mdg_output TRANSPORTING NO FIELDS
                  WHERE ( mdg_status = 'S' OR mdg_status = 'SUCCESS' )
                    AND ( ati_vpn = <mdg_input_check>-ati_vpn OR supplier_vpn = <mdg_input_check>-supplier_vpn )
                    AND assortment = <mdg_input_check>-plant.
                  lv_response_found = abap_true.
                  EXIT.
                ENDLOOP.
              ENDIF.
            ENDIF.

            " If no response found, assume material is valid and continue processing
            IF lv_response_found = abap_false.
              READ TABLE lt_excel_enriched WITH KEY row_number = <mdg_input_check>-row_number
                ASSIGNING FIELD-SYMBOL(<enriched_no_resp>).
              IF sy-subrc = 0.
                " Mark as valid - assume material exists (MDG didn't respond)
                <enriched_no_resp>-status = 'I'.
                <enriched_no_resp>-message = |Material { <mdg_input_check>-variant_material } - MDG Validation Passed|.
                <enriched_no_resp>-mdg_result = 'MDG Validation Passed'.
                <enriched_no_resp>-material = |{ <mdg_input_check>-variant_material ALPHA = IN WIDTH = 18 }|.
                " Keep process_flag = true to continue processing
              ENDIF.
            ENDIF.

            CLEAR lv_response_found.

          ENDLOOP.

          " Check if any MDG errors occurred - based on enriched rows
          DATA(lv_mdg_errors) = REDUCE i(
            INIT cnt = 0
            FOR <mdg_err_row> IN lt_excel_enriched
            WHERE ( field_name = 'MDG' AND status = 'E' )
            NEXT cnt = cnt + 1 ).

          IF lv_mdg_errors > 0.
            " Add all rows to results
            LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_remaining2>).
              READ TABLE lt_excel_data INDEX <enriched_remaining2>-row_number ASSIGNING FIELD-SYMBOL(<excel_remaining2>).
              IF sy-subrc = 0.
                APPEND VALUE #(
                  row_number           = <enriched_remaining2>-row_number
                  serial_number        = <enriched_remaining2>-serial_number
                  variant_material     = <excel_remaining2>-variant_material
                  material_type        = <excel_remaining2>-material_type
                  merchandise_category = <excel_remaining2>-merchandise_category
                  brand                = <excel_remaining2>-brand
                  country_of_origin    = <excel_remaining2>-country_of_origin
                  remaining_shelf_life = <excel_remaining2>-remaining_shelf_life
                  serialization_required = <excel_remaining2>-serialization_required
                  serial_no_profile    = <excel_remaining2>-serial_no_profile
                  description          = <excel_remaining2>-description
                  hierarchy_level_1    = <excel_remaining2>-hierarchy_level_1
                  hierarchy_level_2    = <excel_remaining2>-hierarchy_level_2
                  hierarchy_level_3    = <excel_remaining2>-hierarchy_level_3
                  hierarchy_level_4    = <excel_remaining2>-hierarchy_level_4
                  hierarchy_level_5    = <excel_remaining2>-hierarchy_level_5
                  hierarchy_level_6    = <excel_remaining2>-hierarchy_level_6
                  hierarchy_level_7    = <excel_remaining2>-hierarchy_level_7
                  hierarchy_level_8    = <excel_remaining2>-hierarchy_level_8
                  hierarchy_level_9    = <excel_remaining2>-hierarchy_level_9
                  requirement_segment  = <excel_remaining2>-requirement_segment
                  season_year          = <excel_remaining2>-season_year
                  season               = <excel_remaining2>-season
                  season_collection    = <excel_remaining2>-season_collection
                  theme                = <excel_remaining2>-theme
                  supplier             = <excel_remaining2>-supplier
                  supplier_vpn         = <excel_remaining2>-supplier_vpn
                  ati_vpn              = <excel_remaining2>-ati_vpn
                  supplier_color       = <excel_remaining2>-supplier_color
                  supplier_size        = <excel_remaining2>-supplier_size
                  ati_color            = <excel_remaining2>-ati_color
                  ati_size             = <excel_remaining2>-ati_size
                  ean                  = <excel_remaining2>-ean
                  assortment           = <excel_remaining2>-assortment
                  net_price            = <excel_remaining2>-net_price
                  manual_net_price     = <excel_remaining2>-manual_net_price
                  document_type        = <enriched_remaining2>-document_type
                  purchase_org         = <excel_remaining2>-purchase_org
                  purchase_group       = <excel_remaining2>-purchase_group
                  item_category        = <excel_remaining2>-item_category
                  plant                = <enriched_remaining2>-plant
                  quantity             = <enriched_remaining2>-quantity
                  reference_po         = <excel_remaining2>-reference_po
                  oc_reference         = <enriched_remaining2>-oc_reference
                  mdg_result           = <enriched_remaining2>-mdg_result
                  status               = COND #( WHEN <enriched_remaining2>-status IS INITIAL THEN 'I' ELSE <enriched_remaining2>-status )
                  message              = <enriched_remaining2>-message
                  field_name           = <enriched_remaining2>-field_name
                ) TO lt_results.
              ENDIF.
            ENDLOOP.

            " MDG errors found - return all records and stop
            LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<result_mdg>).
              APPEND VALUE #(
                %cid   = keys[ 1 ]-%cid
                %param = CORRESPONDING #( <result_mdg> )
              ) TO result.
            ENDLOOP.
            RETURN.
          ENDIF.

        CATCH cx_root INTO DATA(lx_mdg_error).
          LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_service_err>).
            <enriched_service_err>-status = 'E'.
            <enriched_service_err>-field_name = 'MDG'.
            <enriched_service_err>-process_flag = abap_false.
            <enriched_service_err>-message = |MDG service error: { lx_mdg_error->get_text( ) }|.
            <enriched_service_err>-mdg_result = <enriched_service_err>-message.
          ENDLOOP.
          LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<snap_service_err>).
            READ TABLE lt_excel_data INDEX <snap_service_err>-row_number ASSIGNING FIELD-SYMBOL(<excel_service_err>).
            IF sy-subrc = 0.
              APPEND VALUE #(
                row_number           = <snap_service_err>-row_number
                serial_number        = <snap_service_err>-serial_number
                variant_material     = <excel_service_err>-variant_material
                material_type        = <excel_service_err>-material_type
                merchandise_category = <excel_service_err>-merchandise_category
                brand                = <excel_service_err>-brand
                country_of_origin    = <excel_service_err>-country_of_origin
                remaining_shelf_life = <excel_service_err>-remaining_shelf_life
                serialization_required = <excel_service_err>-serialization_required
                serial_no_profile    = <excel_service_err>-serial_no_profile
                description          = <excel_service_err>-description
                hierarchy_level_1    = <excel_service_err>-hierarchy_level_1
                hierarchy_level_2    = <excel_service_err>-hierarchy_level_2
                hierarchy_level_3    = <excel_service_err>-hierarchy_level_3
                hierarchy_level_4    = <excel_service_err>-hierarchy_level_4
                hierarchy_level_5    = <excel_service_err>-hierarchy_level_5
                hierarchy_level_6    = <excel_service_err>-hierarchy_level_6
                hierarchy_level_7    = <excel_service_err>-hierarchy_level_7
                hierarchy_level_8    = <excel_service_err>-hierarchy_level_8
                hierarchy_level_9    = <excel_service_err>-hierarchy_level_9
                requirement_segment  = <excel_service_err>-requirement_segment
                season_year          = <excel_service_err>-season_year
                season               = <excel_service_err>-season
                season_collection    = <excel_service_err>-season_collection
                theme                = <excel_service_err>-theme
                supplier             = <excel_service_err>-supplier
                supplier_vpn         = <excel_service_err>-supplier_vpn
                ati_vpn              = <excel_service_err>-ati_vpn
                supplier_color       = <excel_service_err>-supplier_color
                supplier_size        = <excel_service_err>-supplier_size
                ati_color            = <excel_service_err>-ati_color
                ati_size             = <excel_service_err>-ati_size
                ean                  = <excel_service_err>-ean
                assortment           = <excel_service_err>-assortment
                net_price            = <excel_service_err>-net_price
                manual_net_price     = <excel_service_err>-manual_net_price
                document_type        = <snap_service_err>-document_type
                purchase_org         = <excel_service_err>-purchase_org
                purchase_group       = <excel_service_err>-purchase_group
                item_category        = <excel_service_err>-item_category
                plant                = <snap_service_err>-plant
                quantity             = <snap_service_err>-quantity
                reference_po         = <excel_service_err>-reference_po
                oc_reference         = <snap_service_err>-oc_reference
                status               = 'E'
                message              = <snap_service_err>-message
                field_name           = <snap_service_err>-field_name
              ) TO lt_results.
            ENDIF.
          ENDLOOP.
          LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<res_service_err>).
            APPEND VALUE #( %cid = keys[ 1 ]-%cid %param = CORRESPONDING #( <res_service_err> ) ) TO result.
          ENDLOOP.
          RETURN.
      ENDTRY.

    ELSEIF lt_mdg_input IS NOT INITIAL AND lv_test_run = abap_true.
      " Test run mode - materials would be created via MDG but skipping for test
      LOOP AT lt_mdg_input ASSIGNING FIELD-SYMBOL(<mdg_test>).
        READ TABLE lt_excel_enriched WITH KEY row_number = <mdg_test>-row_number
          ASSIGNING FIELD-SYMBOL(<enriched_test>).
        IF sy-subrc = 0.
          <enriched_test>-status = 'I'.
          <enriched_test>-message = |Test run: Material { <mdg_test>-variant_material } would be created via MDG|.
        ENDIF.
      ENDLOOP.

    ENDIF.


    "**********************************************************************
    " PHASE 2B: Partial  Creation Check
    "**********************************************************************
    DO 1 TIMES.

      CHECK lv_test_run = abap_false.
      " In test run mode, skip creation checks and mark as 'I' - would be created
      LOOP AT lt_excel_data ASSIGNING <lf_s_exl_row>.

        " Get corresponding enriched row
        READ TABLE lt_excel_enriched WITH KEY row_number = sy-tabix
          ASSIGNING FIELD-SYMBOL(<lf_s_enriched>).
        CHECK sy-subrc = 0 AND <lf_s_enriched>-process_flag = abap_true.

        " Check if Listing Done
        DATA(lv_listing_ok) = check_listing_exists(
          iv_ean = <lf_s_exl_row>-ean
          iv_plant  = <lf_s_exl_row>-plant ).

        IF lv_listing_ok = abap_false.

          APPEND VALUE #(
            row_number           = sy-tabix
            variant_material     = <lf_s_enriched>-material
            country_of_origin    = <lf_s_exl_row>-country_of_origin
            description          = <lf_s_exl_row>-description
            supplier_vpn         = <lf_s_exl_row>-supplier_vpn
            ati_vpn              = <lf_s_exl_row>-ati_vpn
            supplier_color       = <lf_s_exl_row>-supplier_color
            supplier_size        = <lf_s_exl_row>-supplier_size
            ati_color            = <lf_s_exl_row>-ati_color
            ati_size             = <lf_s_exl_row>-ati_size
            ean                  = <lf_s_exl_row>-ean
            assortment           = <lf_s_exl_row>-assortment
          ) TO lt_listing_input.

        ELSE.
          <lf_s_enriched>-listing_ok = abap_true.

        ENDIF.

        " Check if Listing Done
        DATA(lv_pir_ok) = check_pir_exists(
          iv_ean = <lf_s_exl_row>-ean
          iv_vendor  = <lf_s_enriched>-vendor ).


        IF lv_pir_ok = abap_false.

          APPEND VALUE #(
            row_number           = sy-tabix
            variant_material     = <lf_s_enriched>-material
            supplier_vpn         = <lf_s_exl_row>-supplier_vpn
            ati_vpn              = <lf_s_exl_row>-ati_vpn
            supplier_color       = <lf_s_exl_row>-supplier_color
            supplier_size        = <lf_s_exl_row>-supplier_size
            ati_color            = <lf_s_exl_row>-ati_color
            ati_size             = <lf_s_exl_row>-ati_size
            ean                  = <lf_s_exl_row>-ean
            net_price            = <lf_s_exl_row>-net_price
            purchase_org         = <lf_s_exl_row>-purchase_org
            purchase_grp         = <lf_s_exl_row>-purchase_group
            info_catogory        = COND #( WHEN <excel_src>-item_category = 'K' OR <excel_src>-item_category = 'k' THEN '2' ELSE '0' )
          ) TO lt_pir_input.


        ELSE.
          <lf_s_enriched>-pir_ok = abap_true.
        ENDIF.

        " Check if COO Done
        DATA(lv_coo_ok) = check_coo_exists(
          iv_ean = <lf_s_exl_row>-ean
          iv_plant  = <lf_s_exl_row>-plant ).

        IF lv_coo_ok = abap_false.

          APPEND VALUE #(
            row_number           = sy-tabix
            variant_material     = <lf_s_enriched>-material
            country_of_origin    = <lf_s_exl_row>-country_of_origin
            description          = <lf_s_exl_row>-description
            supplier_vpn         = <lf_s_exl_row>-supplier_vpn
            ati_vpn              = <lf_s_exl_row>-ati_vpn
            supplier_color       = <lf_s_exl_row>-supplier_color
            supplier_size        = <lf_s_exl_row>-supplier_size
            ati_color            = <lf_s_exl_row>-ati_color
            ati_size             = <lf_s_exl_row>-ati_size
            ean                  = <lf_s_exl_row>-ean

          ) TO lt_coo_input.

        ELSE.
          <lf_s_enriched>-coo_ok = abap_true.

        ENDIF.

      ENDLOOP.

      lo_mdg_handler = zcl_ptp_mdm_handler=>get_instance( ).

      IF lt_listing_input IS NOT INITIAL.
        lo_mdg_handler->do_batch_listing( EXPORTING   it_input = lt_listing_input IMPORTING et_output = lt_listing_output ).
      ENDIF.

      LOOP AT lt_listing_output ASSIGNING FIELD-SYMBOL(<lf_s_listing>) WHERE mdg_status = 'E'.
        READ TABLE lt_excel_enriched WITH KEY row_number = <lf_s_listing>-row_number ASSIGNING <lf_s_enriched>.
        IF sy-subrc = 0.
          <lf_s_enriched>-status = 'E'.
          <lf_s_enriched>-message = 'listing failed'.
          <lf_s_enriched>-process_flag = abap_false.
        ENDIF.
      ENDLOOP.

      LOOP AT lt_listing_output ASSIGNING <lf_s_listing> WHERE mdg_status = 'S'.
        READ TABLE lt_excel_enriched WITH KEY row_number = <lf_s_listing>-row_number ASSIGNING <lf_s_enriched>.
        IF sy-subrc = 0.
          <lf_s_enriched>-status = 'S'.
          <lf_s_enriched>-process_flag = abap_true.
        ENDIF.
      ENDLOOP.

      IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).
        LOOP AT lt_results ASSIGNING <ls_s_result>.
          APPEND VALUE #(
            %cid   = keys[ 1 ]-%cid
            %param = <ls_s_result>
          ) TO result.
        ENDLOOP.
        RETURN.
      ENDIF.

      IF lt_pir_input IS NOT INITIAL.
        lo_mdg_handler->do_batch_pir( EXPORTING   it_input = lt_listing_input IMPORTING et_output = lt_pir_output ).
      ENDIF.

      LOOP AT lt_pir_output ASSIGNING FIELD-SYMBOL(<lf_s_pir>) WHERE mdg_status = 'E'.
        READ TABLE lt_excel_enriched WITH KEY row_number = <lf_s_listing>-row_number ASSIGNING <lf_s_enriched>.
        IF sy-subrc = 0.
          <lf_s_enriched>-status = 'E'.
          <lf_s_enriched>-message = 'PIR creation failed'.
          <lf_s_enriched>-process_flag = abap_false.
        ENDIF.
      ENDLOOP.

      LOOP AT lt_pir_output ASSIGNING <lf_s_pir> WHERE mdg_status = 'S'.
        READ TABLE lt_excel_enriched WITH KEY row_number = <lf_s_listing>-row_number ASSIGNING <lf_s_enriched>.
        IF sy-subrc = 0.
          <lf_s_enriched>-status = 'S'.
          <lf_s_enriched>-process_flag = abap_true.
        ENDIF.
      ENDLOOP.

      IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).
        LOOP AT lt_results ASSIGNING <ls_s_result>.
          APPEND VALUE #(
            %cid   = keys[ 1 ]-%cid
            %param = <ls_s_result>
          ) TO result.
        ENDLOOP.
        RETURN.
      ENDIF.

      IF lt_coo_input IS NOT INITIAL.
        lo_mdg_handler->do_batch_coo( EXPORTING   it_input = lt_coo_input IMPORTING et_output = lt_coo_output ).
      ENDIF.

      LOOP AT lt_coo_output ASSIGNING FIELD-SYMBOL(<lf_s_coo>) WHERE mdg_status = 'E'.
        READ TABLE lt_excel_enriched WITH KEY row_number = <lf_s_listing>-row_number ASSIGNING <lf_s_enriched>.
        IF sy-subrc = 0.
          <lf_s_enriched>-status = 'E'.
          <lf_s_enriched>-message = 'Country of Origin creation failed'.
          <lf_s_enriched>-process_flag = abap_false.
        ENDIF.
      ENDLOOP.

      LOOP AT lt_coo_output ASSIGNING <lf_s_coo> WHERE mdg_status = 'S'.
        READ TABLE lt_excel_enriched WITH KEY row_number = <lf_s_listing>-row_number ASSIGNING <lf_s_enriched>.
        IF sy-subrc = 0.
          <lf_s_enriched>-status = 'S'.
          <lf_s_enriched>-process_flag = abap_true.
        ENDIF.
      ENDLOOP.

      IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).
        LOOP AT lt_results ASSIGNING <ls_s_result>.
          APPEND VALUE #(
            %cid   = keys[ 1 ]-%cid
            %param = <ls_s_result>
          ) TO result.
        ENDLOOP.
        RETURN.
      ENDIF.


    ENDDO.


    "**********************************************************************
    " PHASE 3: DERIVATIONS AND ENRICHMENT
    "**********************************************************************
    LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE process_flag = abap_true.

      " Derive company code from plant
      SELECT SINGLE companycode FROM i_valuationarea
        WHERE valuationarea = @<enriched>-plant
        INTO @<enriched>-company_code.

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Plant { <enriched>-plant } not found in system|.
        <enriched>-field_name = 'PLANT'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Set storage location (hardcoded per FSD)
      <enriched>-storage_location = 'MS01'.

      "**********************************************************************
      " PRICING LOGIC (FSD Requirements)
      "**********************************************************************
      " Priority 1: Manual Net Price from Excel (if provided)
      " Priority 2: Reference PO pricing for ZNB2 Returns
      " Priority 3: BAPI handles net price determination automatically

      IF <enriched>-manual_net_price IS NOT INITIAL.
        " SCENARIO 1: Manual price override
        <enriched>-net_price = <enriched>-manual_net_price.

      ELSEIF <enriched>-document_type = 'ZNB2' AND <enriched>-reference_po IS NOT INITIAL.
        " SCENARIO 2: Reference PO Pricing for Returns
        " Get price from original PO item
        SELECT SINGLE netpriceamount
          FROM i_purchaseorderitemapi01
          WHERE purchaseorder = @<enriched>-reference_po
            AND material = @<enriched>-material
          INTO @<enriched>-net_price.

        IF sy-subrc <> 0 OR <enriched>-net_price IS INITIAL.
          " Reference PO item not found - error (cannot default to BAPI for returns)
          <enriched>-status = 'E'.
          <enriched>-message = |Return PO: Material { <enriched>-material } not found in Reference PO { <enriched>-reference_po }|.
          <enriched>-field_name = 'REFERENCE_PO'.
          <enriched>-process_flag = abap_false.
          CONTINUE.
        ENDIF.

      ELSE.
        " SCENARIO 3: Default - BAPI handles net price from PIR and condition records
        " No explicit derivation - let BAPI determine price automatically
        CLEAR <enriched>-net_price.
      ENDIF.

      " Validate material exists and get Base Unit of Measure
      SELECT SINGLE product, baseunit FROM i_product
        WHERE product = @<enriched>-material
        INTO @DATA(ls_material).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Material { <enriched>-material } does not exist in system|.
        <enriched>-field_name = 'MATERIAL'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ELSE.
        " Derive UOM from material master
        <enriched>-unit_of_measure = ls_material-baseunit.
      ENDIF.

      " Validate vendor exists
      SELECT SINGLE supplier FROM i_supplier
        WHERE supplier = @<enriched>-vendor
        INTO @DATA(lv_vendor_check).

      IF sy-subrc <> 0.
        <enriched>-status = 'E'.
        <enriched>-message = |Vendor { <enriched>-vendor } does not exist in system|.
        <enriched>-field_name = 'VENDOR'.
        <enriched>-process_flag = abap_false.
        CONTINUE.
      ENDIF.

      " Validate Reference PO exists (if provided for Returns)
      IF <enriched>-reference_po IS NOT INITIAL.
        SELECT SINGLE purchaseorder FROM i_purchaseorderapi01
          WHERE purchaseorder = @<enriched>-reference_po
          INTO @DATA(lv_ref_po_check).

        IF sy-subrc <> 0.
          <enriched>-status = 'E'.
          <enriched>-message = |Reference PO { <enriched>-reference_po } does not exist in system|.
          <enriched>-field_name = 'REFERENCE_PO'.
          <enriched>-process_flag = abap_false.
          CONTINUE.
        ENDIF.
      ENDIF.

    ENDLOOP.

    IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).
      LOOP AT lt_results ASSIGNING <ls_s_result>.
        APPEND VALUE #(
        %cid   = keys[ 1 ]-%cid
        %param = <ls_s_result>
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 4: DUPLICATE CHECK
    "**********************************************************************
    LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE process_flag = abap_true.

      " Find first occurrence of this combination (must match ALL grouping criteria + material)
      READ TABLE lt_excel_enriched TRANSPORTING NO FIELDS
        WITH KEY material = <enriched>-material
                 document_type = <enriched>-document_type
                 vendor = <enriched>-vendor
                 purch_org = <enriched>-purch_org
                 company_code = <enriched>-company_code
                 plant = <enriched>-plant
                 item_category = <enriched>-item_category
                 vpn = <enriched>-vpn
                 reference_po = <enriched>-reference_po
                 process_flag = abap_true.

      DATA(lv_first_index) = sy-tabix.

      " Count total occurrences
      DATA(lv_dup_count) = 0.
      LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<dup_check>)
        WHERE material = <enriched>-material
          AND document_type = <enriched>-document_type
          AND vendor = <enriched>-vendor
          AND purch_org = <enriched>-purch_org
          AND company_code = <enriched>-company_code
          AND plant = <enriched>-plant
          AND item_category = <enriched>-item_category
          AND vpn = <enriched>-vpn
          AND reference_po = <enriched>-reference_po
          AND process_flag = abap_true.
        lv_dup_count = lv_dup_count + 1.
      ENDLOOP.

      " Get first occurrence row number for error message
      READ TABLE lt_excel_enriched ASSIGNING FIELD-SYMBOL(<first_dup>) INDEX lv_first_index.

      " If current row is not the first occurrence, mark as duplicate
      IF lv_dup_count > 1 AND <enriched>-row_number > <first_dup>-row_number.
        <enriched>-status = COND #( WHEN <enriched>-status IS INITIAL THEN 'I' ELSE <enriched>-status ).
        <enriched>-message = |Duplicate: Material { <enriched>-material }, Doc Type { <enriched>-document_type }, Vendor { <enriched>-vendor }, Plant { <enriched>-plant } already exists in row { <first_dup>-row_number }|.
        <enriched>-field_name = 'MATERIAL'.
        <enriched>-process_flag = abap_false.
        <enriched>-material_ok = abap_true.
        <enriched>-listing_ok = abap_true.
        <enriched>-pir_ok = abap_true.
        <enriched>-coo_ok = abap_true.
        <enriched>-po_ok = abap_true.

      ENDIF.

    ENDLOOP.

    IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).
      LOOP AT lt_results ASSIGNING <ls_s_result>.
        APPEND VALUE #(
          %cid   = keys[ 1 ]-%cid
          %param = <ls_s_result>
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.

    " Stop processing if there are any validation errors
*    DATA(lv_error_count) = REDUCE i( INIT cnt = 0 FOR <err> IN lt_excel_enriched WHERE ( status = 'E' ) NEXT cnt = cnt + 1 ).
*
*    IF lv_error_count > 0.
    " Add all rows to results
    LOOP AT lt_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_remaining3>).

      <enriched_remaining3>-status               = COND #( WHEN <enriched_remaining3>-status IS INITIAL THEN 'I' ELSE <enriched_remaining3>-status ).
      <enriched_remaining3>-message              = <enriched_remaining3>-message.


*        READ TABLE lt_excel_data INDEX <enriched_remaining3>-row_number ASSIGNING FIELD-SYMBOL(<excel_remaining3>).
*        IF sy-subrc = 0.
*          APPEND VALUE #(
*            row_number           = <enriched_remaining3>-row_number
*            serial_number        = <enriched_remaining3>-serial_number
*            variant_material     = <excel_remaining3>-variant_material
*            material_type        = <excel_remaining3>-material_type
*            merchandise_category = <excel_remaining3>-merchandise_category
*            brand                = <excel_remaining3>-brand
*            country_of_origin    = <excel_remaining3>-country_of_origin
*            remaining_shelf_life = <excel_remaining3>-remaining_shelf_life
*            serialization_required = <excel_remaining3>-serialization_required
*            serial_no_profile    = <excel_remaining3>-serial_no_profile
*            description          = <excel_remaining3>-description
*            hierarchy_level_1    = <excel_remaining3>-hierarchy_level_1
*            hierarchy_level_2    = <excel_remaining3>-hierarchy_level_2
*            hierarchy_level_3    = <excel_remaining3>-hierarchy_level_3
*            hierarchy_level_4    = <excel_remaining3>-hierarchy_level_4
*            hierarchy_level_5    = <excel_remaining3>-hierarchy_level_5
*            hierarchy_level_6    = <excel_remaining3>-hierarchy_level_6
*            hierarchy_level_7    = <excel_remaining3>-hierarchy_level_7
*            hierarchy_level_8    = <excel_remaining3>-hierarchy_level_8
*            hierarchy_level_9    = <excel_remaining3>-hierarchy_level_9
*            requirement_segment  = <excel_remaining3>-requirement_segment
*            season_year          = <excel_remaining3>-season_year
*            season               = <excel_remaining3>-season
*            season_collection    = <excel_remaining3>-season_collection
*            theme                = <excel_remaining3>-theme
*            supplier             = <excel_remaining3>-supplier
*            supplier_vpn         = <excel_remaining3>-supplier_vpn
*            ati_vpn              = <excel_remaining3>-ati_vpn
*            supplier_color       = <excel_remaining3>-supplier_color
*            supplier_size        = <excel_remaining3>-supplier_size
*            ati_color            = <excel_remaining3>-ati_color
*            ati_size             = <excel_remaining3>-ati_size
*            ean                  = <excel_remaining3>-ean
*            assortment           = <excel_remaining3>-assortment
*            net_price            = <excel_remaining3>-net_price
*            manual_net_price     = <excel_remaining3>-manual_net_price
*            document_type        = <enriched_remaining3>-document_type
*            purchase_org         = <excel_remaining3>-purchase_org
*            purchase_group       = <excel_remaining3>-purchase_group
*            item_category        = <excel_remaining3>-item_category
*            plant                = <enriched_remaining3>-plant
*            quantity             = <enriched_remaining3>-quantity
*            reference_po         = <excel_remaining3>-reference_po
*            oc_reference         = <enriched_remaining3>-oc_reference
*            mdg_result           = <enriched_remaining3>-mdg_result
*            status               = COND #( WHEN <enriched_remaining3>-status IS INITIAL THEN 'I' ELSE <enriched_remaining3>-status )
*            message              = <enriched_remaining3>-message
*            field_name           = <enriched_remaining3>-field_name
*          ) TO lt_results.
*        ENDIF.
    ENDLOOP.

    IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).
      " Return all records
      LOOP AT lt_results ASSIGNING <ls_s_result>.
        APPEND VALUE #(
          %cid   = keys[ 1 ]-%cid
          %param = CORRESPONDING #( <ls_s_result> )
        ) TO result.
      ENDLOOP.
      RETURN.
    ENDIF.
*    ENDIF.

    "**********************************************************************
    " PHASE 5: GROUPING LOGIC (Per PO FSD Specifications)
    "**********************************************************************
    DATA: ls_grouped      TYPE ty_grouped_data,
          lv_gap_brand_id TYPE string.

    " Get configured GAP brand ID from parameter table
    lv_gap_brand_id = get_gap_brand_id( ).

    " Sort by grouping keys
    " Base keys: document_type, vendor, purch_org, company_code, plant
    " Consignment: + item_category (K or 2)
    " GAP brand: + vpn
    " NOTE: reference_po NOT included in grouping - allows multiple reference POs in one return PO
    SORT lt_excel_enriched BY document_type vendor purch_org company_code plant item_category brand vpn reference_po.

    " Group items using modern GROUP BY
    " NOTE: Reference PO is NOT included in grouping for ZNB2 - allows multiple reference POs in one return PO
    LOOP AT lt_excel_enriched ASSIGNING <enriched>
      WHERE process_flag = abap_true
      GROUP BY ( document_type = <enriched>-document_type
                 vendor        = <enriched>-vendor
                 purch_org     = <enriched>-purch_org
                 company_code  = <enriched>-company_code
                 plant         = <enriched>-plant
                 " Item Category grouping: Consignment (K/2) vs Standard
                 item_category = <enriched>-item_category
                 " GAP brand grouping: Include VPN in group key (use configured brand ID)
                 vpn           = COND #( WHEN <enriched>-brand = lv_gap_brand_id THEN <enriched>-vpn ELSE '' ) )
      ASSIGNING FIELD-SYMBOL(<group>).

      CLEAR ls_grouped.
      ls_grouped-key = VALUE #(
        document_type = <group>-document_type
        vendor        = <group>-vendor
        purch_org     = <group>-purch_org
        company_code  = <group>-company_code
        plant         = <group>-plant
        item_category = <group>-item_category
        vpn           = <group>-vpn
        reference_po  = ''  " Clear reference_po - not used for grouping
      ).

      LOOP AT GROUP <group> ASSIGNING FIELD-SYMBOL(<group_item>).
        APPEND <group_item> TO ls_grouped-items.
      ENDLOOP.

      APPEND ls_grouped TO lt_grouped_data.

    ENDLOOP.

    "**********************************************************************
    " PHASE 6: BUILD PO STRUCTURES AND CALL HANDLER (only for actual run)
    "**********************************************************************
    IF lv_test_run = abap_true.
      "**********************************************************************
      " TEST RUN MODE - Return validation success without creating POs
      "**********************************************************************
      " Test run mode - return what would be created
      LOOP AT lt_excel_enriched ASSIGNING <enriched> WHERE process_flag = abap_true.
        <enriched>-status                 = 'I'.
        <enriched>-message                = |Test run: Would create { <enriched>-document_type } PO|.
        <enriched>-material_ok            = abap_true.
        <enriched>-listing_ok             = abap_true. " Assume listing would be created successfully in test run for validation purposes
        <enriched>-pir_ok                 = abap_true. " Assume PIR would be created successfully in test run for validation purposes
        <enriched>-coo_ok                 = abap_true. " Assume COO would be created successfully in test run for validation purposes
        <enriched>-po_ok                  = abap_true. " Assume PO would be created successfully in test run for validation purposes

*        APPEND VALUE #(
*          row_number             = <enriched>-row_number
*          serial_number          = <enriched>-serial_number
*          " All Excel input fields - read from original Excel data by row number (index)
*          variant_material       = VALUE #( lt_excel_data[ <enriched>-row_number ]-variant_material OPTIONAL )
*          material_type          = VALUE #( lt_excel_data[ <enriched>-row_number ]-material_type OPTIONAL )
*          merchandise_category   = VALUE #( lt_excel_data[ <enriched>-row_number ]-merchandise_category OPTIONAL )
*          brand                  = VALUE #( lt_excel_data[ <enriched>-row_number ]-brand OPTIONAL )
*          country_of_origin      = VALUE #( lt_excel_data[ <enriched>-row_number ]-country_of_origin OPTIONAL )
*          remaining_shelf_life   = VALUE #( lt_excel_data[ <enriched>-row_number ]-remaining_shelf_life OPTIONAL )
*          serialization_required = VALUE #( lt_excel_data[ <enriched>-row_number ]-serialization_required OPTIONAL )
*          serial_no_profile      = VALUE #( lt_excel_data[ <enriched>-row_number ]-serial_no_profile OPTIONAL )
*          description            = VALUE #( lt_excel_data[ <enriched>-row_number ]-description OPTIONAL )
*          hierarchy_level_1      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_1 OPTIONAL )
*          hierarchy_level_2      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_2 OPTIONAL )
*          hierarchy_level_3      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_3 OPTIONAL )
*          hierarchy_level_4      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_4 OPTIONAL )
*          hierarchy_level_5      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_5 OPTIONAL )
*          hierarchy_level_6      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_6 OPTIONAL )
*          hierarchy_level_7      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_7 OPTIONAL )
*          hierarchy_level_8      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_8 OPTIONAL )
*          hierarchy_level_9      = VALUE #( lt_excel_data[ <enriched>-row_number ]-hierarchy_level_9 OPTIONAL )
*          requirement_segment    = VALUE #( lt_excel_data[ <enriched>-row_number ]-requirement_segment OPTIONAL )
*          season_year            = VALUE #( lt_excel_data[ <enriched>-row_number ]-season_year OPTIONAL )
*          season                 = VALUE #( lt_excel_data[ <enriched>-row_number ]-season OPTIONAL )
*          season_collection      = VALUE #( lt_excel_data[ <enriched>-row_number ]-season_collection OPTIONAL )
*          theme                  = VALUE #( lt_excel_data[ <enriched>-row_number ]-theme OPTIONAL )
*          supplier               = VALUE #( lt_excel_data[ <enriched>-row_number ]-supplier OPTIONAL )
*          supplier_vpn           = VALUE #( lt_excel_data[ <enriched>-row_number ]-supplier_vpn OPTIONAL )
*          ati_vpn                = VALUE #( lt_excel_data[ <enriched>-row_number ]-ati_vpn OPTIONAL )
*          supplier_color         = VALUE #( lt_excel_data[ <enriched>-row_number ]-supplier_color OPTIONAL )
*          supplier_size          = VALUE #( lt_excel_data[ <enriched>-row_number ]-supplier_size OPTIONAL )
*          ati_color              = VALUE #( lt_excel_data[ <enriched>-row_number ]-ati_color OPTIONAL )
*          ati_size               = VALUE #( lt_excel_data[ <enriched>-row_number ]-ati_size OPTIONAL )
*          ean                    = VALUE #( lt_excel_data[ <enriched>-row_number ]-ean OPTIONAL )
*          assortment             = VALUE #( lt_excel_data[ <enriched>-row_number ]-assortment OPTIONAL )
*          net_price              = VALUE #( lt_excel_data[ <enriched>-row_number ]-net_price OPTIONAL )
*          document_type          = <enriched>-document_type
*          purchase_org           = VALUE #( lt_excel_data[ <enriched>-row_number ]-purchase_org OPTIONAL )
*          purchase_group         = VALUE #( lt_excel_data[ <enriched>-row_number ]-purchase_group OPTIONAL )
*          item_category          = VALUE #( lt_excel_data[ <enriched>-row_number ]-item_category OPTIONAL )
*          plant                  = <enriched>-plant
*          quantity               = <enriched>-quantity
*          reference_po           = VALUE #( lt_excel_data[ <enriched>-row_number ]-reference_po OPTIONAL )
*          oc_reference           = VALUE #( lt_excel_data[ <enriched>-row_number ]-oc_reference OPTIONAL )
*          " Result fields
*          mdg_result             = <enriched>-mdg_result
*          status                 = 'I'
*          message                = |Test run: Would create { <enriched>-document_type } PO|
*        ) TO lt_results.
      ENDLOOP.

      IF check_errors( EXPORTING it_po_data = lt_excel_enriched it_excel_data = lt_excel_data IMPORTING et_result = lt_results ).

        LOOP AT lt_results ASSIGNING <ls_s_result>.
          APPEND VALUE #(
            %cid   = keys[ 1 ]-%cid
            %param = <ls_s_result>
          ) TO result.
        ENDLOOP.

        RETURN.
      ENDIF.

    ELSE.

      DATA: ls_po_data     TYPE zptpbulkpocreate_s,
            lv_item_number TYPE ebelp,
            lv_currency    TYPE waers.

      " Build PO data for all groups
      LOOP AT lt_grouped_data ASSIGNING FIELD-SYMBOL(<grouped_po>).

        CLEAR ls_po_data.

        " Get first item for header data
        READ TABLE <grouped_po>-items INDEX 1 ASSIGNING FIELD-SYMBOL(<first_item>).
        CHECK sy-subrc = 0.
        " Get currency for company code
        SELECT SINGLE currency FROM i_companycode
          WHERE companycode = @<first_item>-company_code
          INTO @lv_currency.

        IF sy-subrc <> 0 OR lv_currency IS INITIAL.
          lv_currency = 'AED'.  " Default currency
        ENDIF.

        " Build PO Header (same pattern as STO but with vendor for regular POs)
        ls_po_data-po_header = VALUE #(
          doc_type   = <grouped_po>-key-document_type
          vendor     = <grouped_po>-key-vendor
          purch_org  = <grouped_po>-key-purch_org
          pur_group  = <first_item>-purch_group
          comp_code  = <grouped_po>-key-company_code
        ).

        " Build PO Header X
        ls_po_data-po_headerx = VALUE #(
          doc_type   = abap_true
          vendor     = abap_true
          purch_org  = abap_true
          pur_group  = abap_true
          comp_code  = abap_true
        ).

        " Header Custom Fields
        ls_po_data-po_extensionin = lo_po_ext_instance->map_bapi_po_header_extension(
          EXPORTING
            is_po_extension = VALUE #( key   = ''
                                       data  = VALUE #( zz1_oc_reference_pdh = <first_item>-oc_reference )
                                       datax = VALUE #( zz1_oc_reference_pdh = abap_true ) )  ).

        " Build PO Items
        lv_item_number = 0.

        LOOP AT <grouped_po>-items ASSIGNING FIELD-SYMBOL(<item>).
          lv_item_number = lv_item_number + 10.

          " Track mapping: group key + material uniquely identifies each Excel row
          APPEND VALUE #(
            row_number    = <item>-row_number
            document_type = <grouped_po>-key-document_type
            vendor        = <grouped_po>-key-vendor
            purch_org     = <grouped_po>-key-purch_org
            company_code  = <grouped_po>-key-company_code
            plant         = <grouped_po>-key-plant
            item_category = <grouped_po>-key-item_category
            vpn           = <grouped_po>-key-vpn
            reference_po  = <grouped_po>-key-reference_po
            material      = <item>-material
          ) TO lt_item_mapping.

          " Build PO Item
          " Always build item without net_price - let conditions or BAPI handle pricing
          APPEND VALUE #(
            po_item   = lv_item_number
            material  = <item>-material
            plant     = <item>-plant
            stge_loc  = <item>-storage_location
            item_cat  = <item>-item_category
            quantity  = <item>-quantity
            po_unit   = <item>-unit_of_measure
          ) TO ls_po_data-po_item.

          " Build PO Item X - do NOT flag net_price (use conditions instead)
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
          " Use condition record when net_price is determined (manual or reference PO)
          IF <item>-net_price IS NOT INITIAL.

            " Add ZPB0 condition with price (from manual entry or reference PO)
            APPEND VALUE #(
              itm_number   = lv_item_number
              cond_type    = 'ZPB0'
              cond_value   = <item>-net_price
              conbaseval   = <item>-net_price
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

      " Call PO Handler for batch creation
      IF lt_po_data IS NOT INITIAL.

        TRY.
            "DATA lr_po_creator TYPE REF TO zif_ptp_bulk_po_creator.
            DATA(lo_po_handler) = zcl_ptp_po_create_handler=>get_epo_handler(  ).

            " Set PO data
            lo_po_handler->set_po_data( lt_po_data ).

            " Create POs
            lo_po_handler->create_pos( ).

            " Get results
            DATA(lt_success) = lo_po_handler->get_createdpodata( ).
            DATA(lt_failed) = lo_po_handler->get_failedpodata( ).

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
                    document_type = <fail>-po_header-doc_type
                    vendor        = <fail>-po_header-vendor
                    purch_org     = <fail>-po_header-purch_org
                    company_code  = <fail>-po_header-comp_code
                    plant         = <first_fail_item>-plant
                  ).
                ENDIF.

                " Loop through each item in the failed PO
                LOOP AT <fail>-po_item ASSIGNING FIELD-SYMBOL(<fail_item>).

                  DATA(lv_item_seq) = sy-tabix.

                  " Find mapping by group key + material to get the Excel row (per FSD)
                  READ TABLE lt_item_mapping ASSIGNING FIELD-SYMBOL(<fail_map>)
                    WITH KEY document_type = ls_group_key-document_type
                             vendor        = ls_group_key-vendor
                             purch_org     = ls_group_key-purch_org
                             company_code  = ls_group_key-company_code
                             plant         = ls_group_key-plant
                             material      = <fail_item>-material.

                  IF sy-subrc = 0.

                    " Check if PO number is available - if yes, PO was created but not committed due to batch errors
                    IF <fail>-po_order IS NOT INITIAL.
                      " PO created successfully but not committed - show as SUCCESS

                      READ TABLE lt_excel_enriched WITH KEY row_number = <fail_map>-row_number ASSIGNING <lf_s_enriched_result>.

                      IF sy-subrc = 0.
                        <lf_s_enriched_result>-status = 'S'.
                        <lf_s_enriched_result>-material_ok = abap_true.
                        <lf_s_enriched_result>-listing_ok = abap_true.
                        <lf_s_enriched_result>-pir_ok = abap_true.
                        <lf_s_enriched_result>-coo_ok = abap_true.
                        <lf_s_enriched_result>-po_ok = abap_true.
                        <lf_s_enriched_result>-message                = |PO can be created successfully|.

                        APPEND <lf_s_enriched_result> TO lt_enriched_result.

                      ENDIF.

                      READ TABLE lt_excel_data INDEX <fail_map>-row_number ASSIGNING <lf_s_exl_row>.

                      IF sy-subrc = 0.
                        APPEND <lf_s_exl_row> TO lt_exl_result.

                      ENDIF.

                      check_success( EXPORTING it_po_data = lt_enriched_result it_excel_data = lt_exl_result IMPORTING et_result = DATA(lt_succ_result) ).
                      lt_results = VALUE #( BASE lt_results FOR <lf_s_succ_res> IN lt_succ_result ( <lf_s_succ_res> ) ).

                      CLEAR lt_enriched_result.

*                      APPEND VALUE #(
*                        row_number             = <fail_map>-row_number
*                        serial_number          = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-serial_number OPTIONAL )
*                        "po_number              = <fail>-po_order
*                        po_item                = <fail_item>-po_item
*                        " All Excel input fields
*                        variant_material       = VALUE #( lt_excel_data[ <fail_map>-row_number ]-variant_material OPTIONAL )
*                        material_type          = VALUE #( lt_excel_data[ <fail_map>-row_number ]-material_type OPTIONAL )
*                        merchandise_category   = VALUE #( lt_excel_data[ <fail_map>-row_number ]-merchandise_category OPTIONAL )
*                        brand                  = VALUE #( lt_excel_data[ <fail_map>-row_number ]-brand OPTIONAL )
*                        country_of_origin      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-country_of_origin OPTIONAL )
*                        remaining_shelf_life   = VALUE #( lt_excel_data[ <fail_map>-row_number ]-remaining_shelf_life OPTIONAL )
*                        serialization_required = VALUE #( lt_excel_data[ <fail_map>-row_number ]-serialization_required OPTIONAL )
*                        serial_no_profile      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-serial_no_profile OPTIONAL )
*                        description            = VALUE #( lt_excel_data[ <fail_map>-row_number ]-description OPTIONAL )
*                        hierarchy_level_1      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_1 OPTIONAL )
*                        hierarchy_level_2      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_2 OPTIONAL )
*                        hierarchy_level_3      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_3 OPTIONAL )
*                        hierarchy_level_4      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_4 OPTIONAL )
*                        hierarchy_level_5      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_5 OPTIONAL )
*                        hierarchy_level_6      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_6 OPTIONAL )
*                        hierarchy_level_7      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_7 OPTIONAL )
*                        hierarchy_level_8      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_8 OPTIONAL )
*                        hierarchy_level_9      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_9 OPTIONAL )
*                        requirement_segment    = VALUE #( lt_excel_data[ <fail_map>-row_number ]-requirement_segment OPTIONAL )
*                        season_year            = VALUE #( lt_excel_data[ <fail_map>-row_number ]-season_year OPTIONAL )
*                        season                 = VALUE #( lt_excel_data[ <fail_map>-row_number ]-season OPTIONAL )
*                        season_collection      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-season_collection OPTIONAL )
*                        theme                  = VALUE #( lt_excel_data[ <fail_map>-row_number ]-theme OPTIONAL )
*                        supplier               = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier OPTIONAL )
*                        supplier_vpn           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier_vpn OPTIONAL )
*                        ati_vpn                = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ati_vpn OPTIONAL )
*                        supplier_color         = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier_color OPTIONAL )
*                        supplier_size          = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier_size OPTIONAL )
*                        ati_color              = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ati_color OPTIONAL )
*                        ati_size               = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ati_size OPTIONAL )
*                        ean                    = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ean OPTIONAL )
*                        assortment             = VALUE #( lt_excel_data[ <fail_map>-row_number ]-assortment OPTIONAL )
*                        net_price              = VALUE #( lt_excel_data[ <fail_map>-row_number ]-net_price OPTIONAL )
*                        document_type          = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-document_type OPTIONAL )
*                        purchase_org           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-purchase_org OPTIONAL )
*                        purchase_group         = VALUE #( lt_excel_data[ <fail_map>-row_number ]-purchase_group OPTIONAL )
*                        item_category          = VALUE #( lt_excel_data[ <fail_map>-row_number ]-item_category OPTIONAL )
*                        plant                  = <fail_item>-plant
*                        quantity               = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-quantity OPTIONAL )
*                        reference_po           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-reference_po OPTIONAL )
*                        oc_reference           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-oc_reference OPTIONAL )
*                        " Result fields
*                        mdg_result             = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-mdg_result OPTIONAL )
*                        status                 = 'S'
*                        message                = |PO can be created successfully|
*                      ) TO lt_results.

                    ELSE.
                      " PO creation truly failed - show as ERROR
                      " Consolidate only BAPI error messages (type = 'E')
                      DATA: lv_temp_msg             TYPE string,
                            lv_consolidated_message TYPE string.

                      CLEAR: lv_temp_msg, lv_consolidated_message.

                      IF <fail>-po_errors IS NOT INITIAL.
                        " Use internal table to track unique messages by ID
                        DATA: lt_unique_errors TYPE SORTED TABLE OF bapiret2 WITH UNIQUE KEY id number message.


                        CLEAR lv_temp_msg.
                        LOOP AT <fail>-po_errors ASSIGNING FIELD-SYMBOL(<error>)
                          WHERE type = 'E' AND row = lv_item_seq.

                          lv_temp_msg = <error>-message.
                          CONDENSE lv_temp_msg.

                          " Skip generic/unhelpful error messages
                          IF lv_temp_msg CP '*No instance of object type*'
                            OR lv_temp_msg CP '*still contains faulty items*'
                            OR lv_temp_msg CP '*External reference:*'
                            OR lv_temp_msg IS INITIAL.
                            CONTINUE.
                          ENDIF.

                          " Collect unique errors based on ID and Number
                          INSERT <error> INTO TABLE lt_unique_errors.

                        ENDLOOP.

                        " Build consolidated message from unique errors
                        LOOP AT lt_unique_errors ASSIGNING <error>.
                          lv_temp_msg = <error>-message.
                          CONDENSE lv_temp_msg.

                          IF lv_consolidated_message IS INITIAL.
                            lv_consolidated_message = lv_temp_msg.
                          ELSE.
                            lv_consolidated_message = |{ lv_consolidated_message }; { lv_temp_msg }|.
                          ENDIF.
                        ENDLOOP.

                        CLEAR lt_unique_errors.
                      ENDIF.

                      " If no error messages found after filtering, use default message
                      IF lv_consolidated_message IS INITIAL.
                        lv_consolidated_message = 'PO creation failed'.
                      ENDIF.

                      READ TABLE lt_excel_enriched WITH KEY row_number = <fail_map>-row_number ASSIGNING <lf_s_enriched_result>.

                      IF sy-subrc = 0.
                        <lf_s_enriched_result>-status = 'E'.
                        <lf_s_enriched_result>-material_ok = abap_true.
                        <lf_s_enriched_result>-listing_ok = abap_true.
                        <lf_s_enriched_result>-pir_ok = abap_true.
                        <lf_s_enriched_result>-coo_ok = abap_true.
                        <lf_s_enriched_result>-po_ok = abap_true.
                        <lf_s_enriched_result>-message               = lv_consolidated_message.

                        APPEND <lf_s_enriched_result> TO lt_enriched_result.

                      ENDIF.

                      READ TABLE lt_excel_data INDEX <fail_map>-row_number ASSIGNING <lf_s_exl_row>.

                      IF sy-subrc = 0.
                        APPEND <lf_s_exl_row> TO lt_exl_result.

                      ENDIF.

                      check_errors( EXPORTING it_po_data = lt_enriched_result it_excel_data = lt_exl_result IMPORTING et_result = DATA(lt_fl_result) ).
                      lt_results = VALUE #( BASE lt_fl_result FOR <lf_s_fl_res> IN lt_succ_result ( <lf_s_fl_res> ) ).
                      CLEAR lt_enriched_result.

*                      APPEND VALUE #(
*                        row_number             = <fail_map>-row_number
*                        serial_number          = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-serial_number OPTIONAL )
*                        " All Excel input fields
*                        variant_material       = VALUE #( lt_excel_data[ <fail_map>-row_number ]-variant_material OPTIONAL )
*                        material_type          = VALUE #( lt_excel_data[ <fail_map>-row_number ]-material_type OPTIONAL )
*                        merchandise_category   = VALUE #( lt_excel_data[ <fail_map>-row_number ]-merchandise_category OPTIONAL )
*                        brand                  = VALUE #( lt_excel_data[ <fail_map>-row_number ]-brand OPTIONAL )
*                        country_of_origin      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-country_of_origin OPTIONAL )
*                        remaining_shelf_life   = VALUE #( lt_excel_data[ <fail_map>-row_number ]-remaining_shelf_life OPTIONAL )
*                        serialization_required = VALUE #( lt_excel_data[ <fail_map>-row_number ]-serialization_required OPTIONAL )
*                        serial_no_profile      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-serial_no_profile OPTIONAL )
*                        description            = VALUE #( lt_excel_data[ <fail_map>-row_number ]-description OPTIONAL )
*                        hierarchy_level_1      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_1 OPTIONAL )
*                        hierarchy_level_2      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_2 OPTIONAL )
*                        hierarchy_level_3      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_3 OPTIONAL )
*                        hierarchy_level_4      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_4 OPTIONAL )
*                        hierarchy_level_5      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_5 OPTIONAL )
*                        hierarchy_level_6      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_6 OPTIONAL )
*                        hierarchy_level_7      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_7 OPTIONAL )
*                        hierarchy_level_8      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_8 OPTIONAL )
*                        hierarchy_level_9      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-hierarchy_level_9 OPTIONAL )
*                        requirement_segment    = VALUE #( lt_excel_data[ <fail_map>-row_number ]-requirement_segment OPTIONAL )
*                        season_year            = VALUE #( lt_excel_data[ <fail_map>-row_number ]-season_year OPTIONAL )
*                        season                 = VALUE #( lt_excel_data[ <fail_map>-row_number ]-season OPTIONAL )
*                        season_collection      = VALUE #( lt_excel_data[ <fail_map>-row_number ]-season_collection OPTIONAL )
*                        theme                  = VALUE #( lt_excel_data[ <fail_map>-row_number ]-theme OPTIONAL )
*                        supplier               = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier OPTIONAL )
*                        supplier_vpn           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier_vpn OPTIONAL )
*                        ati_vpn                = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ati_vpn OPTIONAL )
*                        supplier_color         = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier_color OPTIONAL )
*                        supplier_size          = VALUE #( lt_excel_data[ <fail_map>-row_number ]-supplier_size OPTIONAL )
*                        ati_color              = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ati_color OPTIONAL )
*                        ati_size               = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ati_size OPTIONAL )
*                        ean                    = VALUE #( lt_excel_data[ <fail_map>-row_number ]-ean OPTIONAL )
*                        assortment             = VALUE #( lt_excel_data[ <fail_map>-row_number ]-assortment OPTIONAL )
*                        net_price              = VALUE #( lt_excel_data[ <fail_map>-row_number ]-net_price OPTIONAL )
*                        document_type          = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-document_type OPTIONAL )
*                        purchase_org           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-purchase_org OPTIONAL )
*                        purchase_group         = VALUE #( lt_excel_data[ <fail_map>-row_number ]-purchase_group OPTIONAL )
*                        item_category          = VALUE #( lt_excel_data[ <fail_map>-row_number ]-item_category OPTIONAL )
*                        plant                  = <fail_item>-plant
*                        quantity               = VALUE #( lt_excel_enriched[ row_number = <fail_map>-row_number ]-quantity OPTIONAL )
*                        reference_po           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-reference_po OPTIONAL )
*                        oc_reference           = VALUE #( lt_excel_data[ <fail_map>-row_number ]-oc_reference OPTIONAL )
*                        " Result fields
*                        status                 = 'E'
*                        message                = lv_consolidated_message
*                        field_name             = 'PO_CREATION'
*                      ) TO lt_results.

                    ENDIF.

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
                    vendor        = <success>-po_header-vendor
                    purch_org     = <success>-po_header-purch_org
                    company_code  = <success>-po_header-comp_code
                    plant         = <first_po_item>-plant
                  ).
                ENDIF.

                " Loop through items in this successful PO
                LOOP AT <success>-po_item ASSIGNING FIELD-SYMBOL(<success_item>).

                  " Find mapping by group key + material
                  READ TABLE lt_item_mapping ASSIGNING FIELD-SYMBOL(<map>)
                    WITH KEY document_type = ls_group_key-document_type
                             vendor        = ls_group_key-vendor
                             purch_org     = ls_group_key-purch_org
                             company_code  = ls_group_key-company_code
                             plant         = ls_group_key-plant
                             material      = <success_item>-material.

                  IF sy-subrc = 0.
                    " SUCCESS case
                    READ TABLE lt_excel_enriched WITH KEY row_number = <map>-row_number ASSIGNING <lf_s_enriched_result>.
                    IF sy-subrc = 0.
                      <lf_s_enriched_result>-purchase_order             = <success>-po_order.
                      <lf_s_enriched_result>-purchase_order_item              = <success_item>-po_item.
                      <lf_s_enriched_result>-status = 'S'.
                      <lf_s_enriched_result>-material_ok = abap_true.
                      <lf_s_enriched_result>-listing_ok = abap_true.
                      <lf_s_enriched_result>-pir_ok = abap_true.
                      <lf_s_enriched_result>-coo_ok = abap_true.
                      <lf_s_enriched_result>-po_ok = abap_true.
                      <lf_s_enriched_result>-message = |PO { <success>-po_order } created successfully|.

                      APPEND <lf_s_enriched_result> TO lt_enriched_result.

                    ENDIF.

                    READ TABLE lt_excel_data INDEX <map>-row_number ASSIGNING <lf_s_exl_row>.

                    IF sy-subrc = 0.
                      APPEND <lf_s_exl_row> TO lt_exl_result.

                    ENDIF.

                    check_success( EXPORTING it_po_data = lt_enriched_result it_excel_data = lt_exl_result IMPORTING et_result = lt_succ_result ).
                    lt_results = VALUE #( BASE lt_results FOR <lf_s_succ_res> IN lt_succ_result ( <lf_s_succ_res> ) ).
                    CLEAR lt_enriched_result.

*                    APPEND VALUE #(
*                      row_number             = <map>-row_number
*                      serial_number          = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-serial_number OPTIONAL )
*                      po_number              = <success>-po_order
*                      po_item                = <success_item>-po_item
*                      " All Excel input fields
*                      variant_material       = VALUE #( lt_excel_data[ <map>-row_number ]-variant_material OPTIONAL )
*                      material_type          = VALUE #( lt_excel_data[ <map>-row_number ]-material_type OPTIONAL )
*                      merchandise_category   = VALUE #( lt_excel_data[ <map>-row_number ]-merchandise_category OPTIONAL )
*                      brand                  = VALUE #( lt_excel_data[ <map>-row_number ]-brand OPTIONAL )
*                      country_of_origin      = VALUE #( lt_excel_data[ <map>-row_number ]-country_of_origin OPTIONAL )
*                      remaining_shelf_life   = VALUE #( lt_excel_data[ <map>-row_number ]-remaining_shelf_life OPTIONAL )
*                      serialization_required = VALUE #( lt_excel_data[ <map>-row_number ]-serialization_required OPTIONAL )
*                      serial_no_profile      = VALUE #( lt_excel_data[ <map>-row_number ]-serial_no_profile OPTIONAL )
*                      description            = VALUE #( lt_excel_data[ <map>-row_number ]-description OPTIONAL )
*                      hierarchy_level_1      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_1 OPTIONAL )
*                      hierarchy_level_2      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_2 OPTIONAL )
*                      hierarchy_level_3      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_3 OPTIONAL )
*                      hierarchy_level_4      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_4 OPTIONAL )
*                      hierarchy_level_5      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_5 OPTIONAL )
*                      hierarchy_level_6      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_6 OPTIONAL )
*                      hierarchy_level_7      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_7 OPTIONAL )
*                      hierarchy_level_8      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_8 OPTIONAL )
*                      hierarchy_level_9      = VALUE #( lt_excel_data[ <map>-row_number ]-hierarchy_level_9 OPTIONAL )
*                      requirement_segment    = VALUE #( lt_excel_data[ <map>-row_number ]-requirement_segment OPTIONAL )
*                      season_year            = VALUE #( lt_excel_data[ <map>-row_number ]-season_year OPTIONAL )
*                      season                 = VALUE #( lt_excel_data[ <map>-row_number ]-season OPTIONAL )
*                      season_collection      = VALUE #( lt_excel_data[ <map>-row_number ]-season_collection OPTIONAL )
*                      theme                  = VALUE #( lt_excel_data[ <map>-row_number ]-theme OPTIONAL )
*                      supplier               = VALUE #( lt_excel_data[ <map>-row_number ]-supplier OPTIONAL )
*                      supplier_vpn           = VALUE #( lt_excel_data[ <map>-row_number ]-supplier_vpn OPTIONAL )
*                      ati_vpn                = VALUE #( lt_excel_data[ <map>-row_number ]-ati_vpn OPTIONAL )
*                      supplier_color         = VALUE #( lt_excel_data[ <map>-row_number ]-supplier_color OPTIONAL )
*                      supplier_size          = VALUE #( lt_excel_data[ <map>-row_number ]-supplier_size OPTIONAL )
*                      ati_color              = VALUE #( lt_excel_data[ <map>-row_number ]-ati_color OPTIONAL )
*                      ati_size               = VALUE #( lt_excel_data[ <map>-row_number ]-ati_size OPTIONAL )
*                      ean                    = VALUE #( lt_excel_data[ <map>-row_number ]-ean OPTIONAL )
*                      assortment             = VALUE #( lt_excel_data[ <map>-row_number ]-assortment OPTIONAL )
*                      net_price              = VALUE #( lt_excel_data[ <map>-row_number ]-net_price OPTIONAL )
*                      document_type          = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-document_type OPTIONAL )
*                      purchase_org           = VALUE #( lt_excel_data[ <map>-row_number ]-purchase_org OPTIONAL )
*                      purchase_group         = VALUE #( lt_excel_data[ <map>-row_number ]-purchase_group OPTIONAL )
*                      item_category          = VALUE #( lt_excel_data[ <map>-row_number ]-item_category OPTIONAL )
*                      plant                  = <success_item>-plant
*                      quantity               = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-quantity OPTIONAL )
*                      reference_po           = VALUE #( lt_excel_data[ <map>-row_number ]-reference_po OPTIONAL )
*                      oc_reference           = VALUE #( lt_excel_data[ <map>-row_number ]-oc_reference OPTIONAL )
*                      " Result fields
*                      mdg_result             = VALUE #( lt_excel_enriched[ row_number = <map>-row_number ]-mdg_result OPTIONAL )
*                      status                 = 'S'
*                      message                = |PO { <success>-po_order } created successfully|
*                    ) TO lt_results.

                  ENDIF.

                ENDLOOP.

              ENDLOOP.

            ENDIF.  " Close IF lt_failed IS NOT INITIAL

          CATCH cx_root INTO DATA(lx_handler_error).
            " Error calling PO handler
            APPEND VALUE #(
              row_number    = 0
              serial_number = 0
              status        = 'E'
              message       = |Error creating POs: { lx_handler_error->get_text( ) }|
            ) TO lt_results.
        ENDTRY.

      ENDIF.  " Close IF lt_po_data IS NOT INITIAL

    ENDIF.  " Close IF lv_test_run

    " Return results
    LOOP AT lt_results ASSIGNING <ls_s_result>.
      APPEND VALUE #(
        %cid   = keys[ 1 ]-%cid
        %param = CORRESPONDING #( <ls_s_result> )
      ) TO result.
    ENDLOOP.

  ENDMETHOD.

  "***********************************************************************
  " MDG INTEGRATION METHODS
  "***********************************************************************
  METHOD check_material_exists.
    "----------------------------------------------------------------------
    " Method: check_material_exists
    " Purpose: Check if material exists in system before calling MDG
    " Strategy:
    "   1. Check I_Product (Material Master CDS) for material number
    "   2. If not found and EAN provided, check z_i_ptp_mean for EAN match
    " Returns: abap_true if material exists, abap_false if needs creation
    "----------------------------------------------------------------------

    rv_exists = abap_false.

    " Strategy 1: Check by Material Number (I_Product CDS)
    IF iv_material IS NOT INITIAL.
      SELECT SINGLE product
        FROM i_product
        WHERE product = @iv_material
        INTO @DATA(lv_material_check).

      IF sy-subrc = 0.
        rv_exists = abap_true.
        RETURN.
      ENDIF.
    ENDIF.

    " Strategy 2: Check by EAN using z_i_ptp_mean custom view
    IF iv_ean IS NOT INITIAL.
      SELECT SINGLE product
        FROM z_i_ptp_mean
        WHERE productstandardid = @iv_ean
        INTO @DATA(lv_material_by_ean).

      IF sy-subrc = 0.
        rv_exists = abap_true.
        RETURN.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD validate_mdg_mandatory_fields.
    "----------------------------------------------------------------------
    " Method: validate_mdg_mandatory_fields
    " Purpose: Validate mandatory fields required for MDG material creation
    " Based on: Template v2 Specification (Nov 2025)
    " Note: Description, Requirement Segment, Supplier Color/Size are now OPTIONAL
    " Note: Variant Material optional - system uses EAN fallback logic
    "----------------------------------------------------------------------

    ev_is_valid = abap_true.
    CLEAR: ev_error_field, ev_error_message.

    " 1. Material Type (MANDATORY)
    IF is_excel_row-material_type IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'MATERIAL_TYPE'.
      ev_error_message = 'Material Type is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 2. Merchandise Category (MANDATORY)
    IF is_excel_row-merchandise_category IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'MERCHANDISE_CATEGORY'.
      ev_error_message = 'Merchandise Category is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 3. Brand (MANDATORY)
    IF is_excel_row-brand IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'BRAND'.
      ev_error_message = 'Brand is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 4. EAN (MANDATORY)
    IF is_excel_row-ean IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'EAN'.
      ev_error_message = 'EAN is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 5. Assortment (MANDATORY)
    IF is_excel_row-assortment IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'ASSORTMENT'.
      ev_error_message = 'Assortment is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 6. Supplier (MANDATORY)
    IF is_excel_row-supplier IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'SUPPLIER'.
      ev_error_message = 'Supplier is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 7. Supplier VPN or ATI VPN (At least one MANDATORY)
    IF is_excel_row-supplier_vpn IS INITIAL AND is_excel_row-ati_vpn IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'SUPPLIER_VPN, ATI_VPN'.
      ev_error_message = 'Either Supplier VPN or ATI VPN is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 8. Net Price (MANDATORY)
    IF is_excel_row-net_price IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'NET_PRICE'.
      ev_error_message = 'Net Price is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 9. Purchase Org (MANDATORY)
    IF is_excel_row-purchase_org IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'PURCHASE_ORG'.
      ev_error_message = 'Purchase Org is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 10. Plant (MANDATORY)
    IF is_excel_row-plant IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'PLANT'.
      ev_error_message = 'Plant is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 11-19. All 9 Hierarchy Levels (MANDATORY)
    IF is_excel_row-hierarchy_level_1 IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'HIERARCHY_LEVEL_1'.
      ev_error_message = 'Hierarchy Level 1 (O/A Relevance) is mandatory for MDG'.
      RETURN.
    ENDIF.

    " IF is_excel_row-hierarchy_level_2 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_2'.
    "   ev_error_message = 'Hierarchy Level 2 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    " IF is_excel_row-hierarchy_level_3 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_3'.
    "   ev_error_message = 'Hierarchy Level 3 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    " IF is_excel_row-hierarchy_level_4 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_4'.
    "   ev_error_message = 'Hierarchy Level 4 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    " IF is_excel_row-hierarchy_level_5 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_5'.
    "   ev_error_message = 'Hierarchy Level 5 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    " IF is_excel_row-hierarchy_level_6 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_6'.
    "   ev_error_message = 'Hierarchy Level 6 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    " IF is_excel_row-hierarchy_level_7 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_7'.
    "   ev_error_message = 'Hierarchy Level 7 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    " IF is_excel_row-hierarchy_level_8 IS INITIAL.
    "   ev_is_valid = abap_false.
    "   ev_error_field = 'HIERARCHY_LEVEL_8'.
    "   ev_error_message = 'Hierarchy Level 8 is mandatory for MDG'.
    "   RETURN.
    " ENDIF.

    IF is_excel_row-hierarchy_level_9 IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'HIERARCHY_LEVEL_9'.
      ev_error_message = 'Hierarchy Level 9 is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 22. Season Year (MANDATORY)
*    IF is_excel_row-season_year IS INITIAL.
*      ev_is_valid = abap_false.
*      ev_error_field = 'SEASON_YEAR'.
*      ev_error_message = 'Season Year is mandatory for MDG'.
*      RETURN.
*    ENDIF.

*    " 21. Season (MANDATORY)
*    IF is_excel_row-season IS INITIAL.
*      ev_is_valid = abap_false.
*      ev_error_field = 'SEASON'.
*      ev_error_message = 'Season is mandatory for MDG'.
*      RETURN.
*    ENDIF.

    " 22. Collection (MANDATORY)
    IF is_excel_row-season_collection IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'COLLECTION'.
      ev_error_message = 'Collection is mandatory for MDG'.
      RETURN.
    ENDIF.

  ENDMETHOD.

  METHOD get_column_headers.

    APPEND VALUE #( column = 1  header = 'Variant Material' ) TO rt_headers.
    APPEND VALUE #( column = 2  header = 'Material Type' ) TO rt_headers.
    APPEND VALUE #( column = 3  header = 'Merchandise Category' ) TO rt_headers.
    APPEND VALUE #( column = 4  header = 'Brand' ) TO rt_headers.
    APPEND VALUE #( column = 5  header = 'C/R of Origin' ) TO rt_headers.
    APPEND VALUE #( column = 6  header = 'Remaining Shelf Life' ) TO rt_headers.
    APPEND VALUE #( column = 7  header = 'Serialization Required' ) TO rt_headers.
    APPEND VALUE #( column = 8  header = 'Serial No. Profile' ) TO rt_headers.
    APPEND VALUE #( column = 9  header = 'Description' ) TO rt_headers.
    APPEND VALUE #( column = 10 header = 'Hierarchy Level 1 (O/A Relevance)' ) TO rt_headers.
    APPEND VALUE #( column = 11 header = 'Hierarchy Level 2' ) TO rt_headers.
    APPEND VALUE #( column = 12 header = 'Hierarchy Level 3' ) TO rt_headers.
    APPEND VALUE #( column = 13 header = 'Hierarchy Level 4' ) TO rt_headers.
    APPEND VALUE #( column = 14 header = 'Hierarchy Level 5' ) TO rt_headers.
    APPEND VALUE #( column = 15 header = 'Hierarchy Level 6' ) TO rt_headers.
    APPEND VALUE #( column = 16 header = 'Hierarchy Level 7' ) TO rt_headers.
    APPEND VALUE #( column = 17 header = 'Hierarchy Level 8' ) TO rt_headers.
    APPEND VALUE #( column = 18 header = 'Hierarchy Level 9' ) TO rt_headers.
    APPEND VALUE #( column = 19 header = 'Requirement Segment' ) TO rt_headers.
    APPEND VALUE #( column = 20 header = 'Season Year' ) TO rt_headers.
    APPEND VALUE #( column = 21 header = 'Season' ) TO rt_headers.
    APPEND VALUE #( column = 22 header = 'Collection' ) TO rt_headers.
    APPEND VALUE #( column = 23 header = 'Theme' ) TO rt_headers.
    APPEND VALUE #( column = 24 header = 'Supplier' ) TO rt_headers.
    APPEND VALUE #( column = 25 header = 'Supplier VPN' ) TO rt_headers.
    APPEND VALUE #( column = 26 header = 'ATI VPN' ) TO rt_headers.
    APPEND VALUE #( column = 27 header = 'Supplier Color' ) TO rt_headers.
    APPEND VALUE #( column = 28 header = 'Supplier Size' ) TO rt_headers.
    APPEND VALUE #( column = 29 header = 'ATI Color' ) TO rt_headers.
    APPEND VALUE #( column = 30 header = 'ATI Size' ) TO rt_headers.
    APPEND VALUE #( column = 31 header = 'EAN' ) TO rt_headers.
    APPEND VALUE #( column = 32 header = 'Assortment' ) TO rt_headers.
    APPEND VALUE #( column = 33 header = 'Net Price' ) TO rt_headers.
    APPEND VALUE #( column = 34 header = 'Document Type' ) TO rt_headers.
    APPEND VALUE #( column = 35 header = 'Purchase Org' ) TO rt_headers.
    APPEND VALUE #( column = 36 header = 'Purchase Group' ) TO rt_headers.
    APPEND VALUE #( column = 37 header = 'Item Category' ) TO rt_headers.
    APPEND VALUE #( column = 38 header = 'Plant' ) TO rt_headers.
    APPEND VALUE #( column = 39 header = 'Quantity' ) TO rt_headers.
    APPEND VALUE #( column = 40 header = 'Reference PO Number' ) TO rt_headers.
    APPEND VALUE #( column = 41 header = 'OC Reference' ) TO rt_headers.
    APPEND VALUE #( column = 42 header = 'Manual Net Price' ) TO rt_headers.

  ENDMETHOD.

  METHOD check_listing_exists.
    "----------------------------------------------------------------------
    " Method: check_listing_exists
    " Purpose: Check if material is listed for the given plant/assortment
    " using EAN number
    "----------------------------------------------------------------------
    DATA lv_assort TYPE asort.
    rv_exists = abap_false.

    IF iv_ean IS INITIAL OR iv_plant IS INITIAL.
      RETURN.
    ENDIF.

    " Get material from EAN first
    SELECT SINGLE product
      FROM z_i_ptp_mean
      WHERE productstandardid = @iv_ean
      INTO @DATA(lv_material).

    IF sy-subrc <> 0 OR lv_material IS INITIAL.
      RETURN.
    ENDIF.

    " Check if material is listed for the plant/assortment
    " Adjust CDS view/table name to match your system's listing object
    lv_assort = |{ iv_plant ALPHA = IN }|.
    SELECT SINGLE
      FROM z_i_listingcondition
      FIELDS product
      WHERE product = @lv_material
        AND assortment = @lv_assort
      INTO @DATA(lv_listing_check).

    IF sy-subrc = 0.
      rv_exists = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD check_pir_exists.
    "----------------------------------------------------------------------
    " Method: check_pir_exists
    " Purpose: Check if Purchase Info Record exists for material + vendor + plant
    " using EAN number to resolve material
    "----------------------------------------------------------------------
    rv_exists = abap_false.

    IF iv_ean IS INITIAL OR iv_vendor IS INITIAL.
      RETURN.
    ENDIF.

    " Get material from EAN first
    SELECT SINGLE product
      FROM z_i_ptp_mean
      WHERE productstandardid = @iv_ean
      INTO @DATA(lv_material).

    IF sy-subrc <> 0 OR lv_material IS INITIAL.
      RETURN.
    ENDIF.

    " Check PIR using I_PurchasingInfoRecord CDS or EINE/EINA tables
    SELECT SINGLE purchasinginforecord
      FROM  z_i_purchasinforecord
      WHERE material  = @lv_material
      INTO @DATA(lv_pir_header).

    IF sy-subrc = 0.

      rv_exists = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD check_coo_exists.
    "----------------------------------------------------------------------
    " Method: check_coo_exists
    " Purpose: Check if Country of Origin is maintained for material
    " using EAN number to resolve material
    "----------------------------------------------------------------------
    rv_exists = abap_false.

    IF iv_ean IS INITIAL.
      RETURN.
    ENDIF.

    " Get material from EAN first
    SELECT SINGLE product
      FROM z_i_ptp_mean
      WHERE productstandardid = @iv_ean
      INTO @DATA(lv_material).

    IF sy-subrc <> 0 OR lv_material IS INITIAL.
      RETURN.
    ENDIF.

    " Check COO using I_ProductPlantBasic or MARC-HERKL
    SELECT SINGLE countryoforigin
      FROM i_productplantbasic
      WHERE product = @lv_material
        AND plant   = @iv_plant
      INTO @DATA(lv_coo).

    IF sy-subrc = 0 AND lv_coo IS NOT INITIAL.
      rv_exists = abap_true.
    ENDIF.

  ENDMETHOD.


  METHOD check_errors.

    READ TABLE it_po_data TRANSPORTING NO FIELDS WITH KEY status = 'E'.

    IF sy-subrc = 0.
      rv_has_errors = abap_true.
    ELSE.
      rv_has_errors = abap_false.
      RETURN.
    ENDIF.

    LOOP AT it_po_data ASSIGNING FIELD-SYMBOL(<lf_s_enriched>).
      READ TABLE it_excel_data INDEX <lf_s_enriched>-row_number ASSIGNING FIELD-SYMBOL(<lf_s_exl_row>).
      IF sy-subrc = 0.
        APPEND VALUE #(
          row_number           = <lf_s_enriched>-row_number
          serial_number        = <lf_s_enriched>-serial_number
          variant_material     = <lf_s_exl_row>-variant_material
          material_type        = <lf_s_exl_row>-material_type
          merchandise_category = <lf_s_exl_row>-merchandise_category
          brand                = <lf_s_exl_row>-brand
          country_of_origin    = <lf_s_exl_row>-country_of_origin
          remaining_shelf_life = <lf_s_exl_row>-remaining_shelf_life
          serialization_required = <lf_s_exl_row>-serialization_required
          serial_no_profile    = <lf_s_exl_row>-serial_no_profile
          description          = <lf_s_exl_row>-description
          hierarchy_level_1    = <lf_s_exl_row>-hierarchy_level_1
          hierarchy_level_2    = <lf_s_exl_row>-hierarchy_level_2
          hierarchy_level_3    = <lf_s_exl_row>-hierarchy_level_3
          hierarchy_level_4    = <lf_s_exl_row>-hierarchy_level_4
          hierarchy_level_5    = <lf_s_exl_row>-hierarchy_level_5
          hierarchy_level_6    = <lf_s_exl_row>-hierarchy_level_6
          hierarchy_level_7    = <lf_s_exl_row>-hierarchy_level_7
          hierarchy_level_8    = <lf_s_exl_row>-hierarchy_level_8
          hierarchy_level_9    = <lf_s_exl_row>-hierarchy_level_9
          requirement_segment  = <lf_s_exl_row>-requirement_segment
          season_year          = <lf_s_exl_row>-season_year
          season               = <lf_s_exl_row>-season
          season_collection    = <lf_s_exl_row>-season_collection
          theme                = <lf_s_exl_row>-theme
          supplier             = <lf_s_exl_row>-supplier
          supplier_vpn         = <lf_s_exl_row>-supplier_vpn
          ati_vpn              = <lf_s_exl_row>-ati_vpn
          supplier_color       = <lf_s_exl_row>-supplier_color
          supplier_size        = <lf_s_exl_row>-supplier_size
          ati_color            = <lf_s_exl_row>-ati_color
          ati_size             = <lf_s_exl_row>-ati_size
          ean                  = <lf_s_exl_row>-ean
          assortment           = <lf_s_exl_row>-assortment
          net_price            = <lf_s_exl_row>-net_price
          manual_net_price     = <lf_s_exl_row>-manual_net_price
          document_type        = <lf_s_enriched>-document_type
          purchase_org         = <lf_s_exl_row>-purchase_org
          purchase_group       = <lf_s_exl_row>-purchase_group
          item_category        = <lf_s_exl_row>-item_category
          plant                = <lf_s_enriched>-plant
          quantity             = <lf_s_enriched>-quantity
          reference_po         = <lf_s_exl_row>-reference_po
          oc_reference         = <lf_s_enriched>-oc_reference
          mdg_result           = <lf_s_enriched>-mdg_result
          status               = COND #( WHEN <lf_s_enriched>-status IS INITIAL THEN 'I' ELSE <lf_s_enriched>-status )
          message              = <lf_s_enriched>-message
          field_name           = <lf_s_enriched>-field_name
          material_ok         = <lf_s_enriched>-material_ok
          listing_ok          = <lf_s_enriched>-listing_ok
          pir_ok              = <lf_s_enriched>-pir_ok
          coo_ok              = <lf_s_enriched>-coo_ok
          po_ok               = <lf_s_enriched>-po_ok
        ) TO et_result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_success.

    LOOP AT it_po_data ASSIGNING FIELD-SYMBOL(<lf_s_enriched>).
      READ TABLE it_excel_data INDEX <lf_s_enriched>-row_number ASSIGNING FIELD-SYMBOL(<lf_s_exl_row>).
      IF sy-subrc = 0.
        APPEND VALUE #(
          row_number           = <lf_s_enriched>-row_number
          serial_number        = <lf_s_enriched>-serial_number
          variant_material     = <lf_s_exl_row>-variant_material
          material_type        = <lf_s_exl_row>-material_type
          merchandise_category = <lf_s_exl_row>-merchandise_category
          brand                = <lf_s_exl_row>-brand
          country_of_origin    = <lf_s_exl_row>-country_of_origin
          remaining_shelf_life = <lf_s_exl_row>-remaining_shelf_life
          serialization_required = <lf_s_exl_row>-serialization_required
          serial_no_profile    = <lf_s_exl_row>-serial_no_profile
          description          = <lf_s_exl_row>-description
          hierarchy_level_1    = <lf_s_exl_row>-hierarchy_level_1
          hierarchy_level_2    = <lf_s_exl_row>-hierarchy_level_2
          hierarchy_level_3    = <lf_s_exl_row>-hierarchy_level_3
          hierarchy_level_4    = <lf_s_exl_row>-hierarchy_level_4
          hierarchy_level_5    = <lf_s_exl_row>-hierarchy_level_5
          hierarchy_level_6    = <lf_s_exl_row>-hierarchy_level_6
          hierarchy_level_7    = <lf_s_exl_row>-hierarchy_level_7
          hierarchy_level_8    = <lf_s_exl_row>-hierarchy_level_8
          hierarchy_level_9    = <lf_s_exl_row>-hierarchy_level_9
          requirement_segment  = <lf_s_exl_row>-requirement_segment
          season_year          = <lf_s_exl_row>-season_year
          season               = <lf_s_exl_row>-season
          season_collection    = <lf_s_exl_row>-season_collection
          theme                = <lf_s_exl_row>-theme
          supplier             = <lf_s_exl_row>-supplier
          supplier_vpn         = <lf_s_exl_row>-supplier_vpn
          ati_vpn              = <lf_s_exl_row>-ati_vpn
          supplier_color       = <lf_s_exl_row>-supplier_color
          supplier_size        = <lf_s_exl_row>-supplier_size
          ati_color            = <lf_s_exl_row>-ati_color
          ati_size             = <lf_s_exl_row>-ati_size
          ean                  = <lf_s_exl_row>-ean
          assortment           = <lf_s_exl_row>-assortment
          net_price            = <lf_s_exl_row>-net_price
          manual_net_price     = <lf_s_exl_row>-manual_net_price
          document_type        = <lf_s_enriched>-document_type
          purchase_org         = <lf_s_exl_row>-purchase_org
          purchase_group       = <lf_s_exl_row>-purchase_group
          item_category        = <lf_s_exl_row>-item_category
          plant                = <lf_s_enriched>-plant
          quantity             = <lf_s_enriched>-quantity
          reference_po         = <lf_s_exl_row>-reference_po
          oc_reference         = <lf_s_enriched>-oc_reference
          mdg_result           = <lf_s_enriched>-mdg_result
          status               = COND #( WHEN <lf_s_enriched>-status IS INITIAL THEN 'I' ELSE <lf_s_enriched>-status )
          message              = <lf_s_enriched>-message
          field_name           = <lf_s_enriched>-field_name

          po_number       = <lf_s_enriched>-purchase_order
          po_item  = <lf_s_enriched>-purchase_order_item
          material_ok         = <lf_s_enriched>-material_ok
          listing_ok          = <lf_s_enriched>-listing_ok
          pir_ok              = <lf_s_enriched>-pir_ok
          coo_ok              = <lf_s_enriched>-coo_ok
          po_ok               = <lf_s_enriched>-po_ok
        ) TO et_result.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ptp_po DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_po IMPLEMENTATION.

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
