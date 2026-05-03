CLASS zcl_ptp_po_excel_processor DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ptp_excel_processor.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.

CLASS zcl_ptp_po_excel_processor IMPLEMENTATION.

  METHOD zif_ptp_excel_processor~get_column_count.
    rv_count = 42.
  ENDMETHOD.

  METHOD zif_ptp_excel_processor~get_template_name.
    rv_name = 'PO Creation Template'.
  ENDMETHOD.

  METHOD zif_ptp_excel_processor~get_column_headers.
    rt_headers = VALUE #(
      ( column = 1  header = 'Variant Material' )
      ( column = 2  header = 'Material Type' )
      ( column = 3  header = 'Merchandise Category' )
      ( column = 4  header = 'Brand' )
      ( column = 5  header = 'C/R of Origin' )
      ( column = 6  header = 'Remaining Shelf Life' )
      ( column = 7  header = 'Serialization Required' )
      ( column = 8  header = 'Serial No. Profile' )
      ( column = 9  header = 'Description' )
      ( column = 10 header = 'Hierarchy Level 1 (O/A Relevance)' )
      ( column = 11 header = 'Hierarchy Level 2' )
      ( column = 12 header = 'Hierarchy Level 3' )
      ( column = 13 header = 'Hierarchy Level 4' )
      ( column = 14 header = 'Hierarchy Level 5' )
      ( column = 15 header = 'Hierarchy Level 6' )
      ( column = 16 header = 'Hierarchy Level 7' )
      ( column = 17 header = 'Hierarchy Level 8' )
      ( column = 18 header = 'Hierarchy Level 9' )
      ( column = 19 header = 'Requirement Segment' )
      ( column = 20 header = 'Season Year' )
      ( column = 21 header = 'Season' )
      ( column = 22 header = 'Collection' )
      ( column = 23 header = 'Theme' )
      ( column = 24 header = 'Supplier' )
      ( column = 25 header = 'Supplier VPN' )
      ( column = 26 header = 'ATI VPN' )
      ( column = 27 header = 'Supplier Color' )
      ( column = 28 header = 'Supplier Size' )
      ( column = 29 header = 'ATI Color' )
      ( column = 30 header = 'ATI Size' )
      ( column = 31 header = 'EAN' )
      ( column = 32 header = 'Assortment' )
      ( column = 33 header = 'Net Price' )
      ( column = 34 header = 'Document Type' )
      ( column = 35 header = 'Purchase Org' )
      ( column = 36 header = 'Purchase Group' )
      ( column = 37 header = 'Item Category' )
      ( column = 38 header = 'Plant' )
      ( column = 39 header = 'Quantity' )
      ( column = 40 header = 'Reference PO Number' )
      ( column = 41 header = 'OC Reference' )
      ( column = 42 header = 'Manual Net Price' )
    ).
  ENDMETHOD.

  METHOD zif_ptp_excel_processor~validate_headers.
    DATA(lt_expected) = zif_ptp_excel_processor~get_column_headers( ).
    rs_result-is_valid = abap_true.

    LOOP AT lt_expected INTO DATA(ls_expected).
      READ TABLE it_excel_cells INTO DATA(ls_cell)
        WITH KEY row = iv_header_row col = ls_expected-column.
      IF sy-subrc <> 0 OR to_upper( condense( ls_cell-value ) ) <> to_upper( condense( ls_expected-header ) ).
        rs_result-is_valid = abap_false.
        rs_result-error_field = ls_expected-header.
        rs_result-error_message = |Column { ls_expected-column }: Expected "{ ls_expected-header }"|.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_ptp_excel_processor~validate_mandatory_fields.
    rs_result-is_valid = abap_true.
    FIELD-SYMBOLS: <field> TYPE any.

    ASSIGN COMPONENT 'MATERIAL_TYPE' OF STRUCTURE is_row TO <field>.
    IF sy-subrc = 0 AND <field> IS INITIAL.
      rs_result-is_valid = abap_false.
      rs_result-error_field = 'MATERIAL_TYPE'.
      rs_result-error_message = 'Material Type is mandatory'.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT 'MERCHANDISE_CATEGORY' OF STRUCTURE is_row TO <field>.
    IF sy-subrc = 0 AND <field> IS INITIAL.
      rs_result-is_valid = abap_false.
      rs_result-error_field = 'MERCHANDISE_CATEGORY'.
      rs_result-error_message = 'Merchandise Category is mandatory'.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT 'EAN' OF STRUCTURE is_row TO <field>.
    IF sy-subrc = 0 AND <field> IS INITIAL.
      rs_result-is_valid = abap_false.
      rs_result-error_field = 'EAN'.
      rs_result-error_message = 'EAN is mandatory'.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT 'SUPPLIER' OF STRUCTURE is_row TO <field>.
    IF sy-subrc = 0 AND <field> IS INITIAL.
      rs_result-is_valid = abap_false.
      rs_result-error_field = 'SUPPLIER'.
      rs_result-error_message = 'Supplier is mandatory'.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT 'PURCHASE_ORG' OF STRUCTURE is_row TO <field>.
    IF sy-subrc = 0 AND <field> IS INITIAL.
      rs_result-is_valid = abap_false.
      rs_result-error_field = 'PURCHASE_ORG'.
      rs_result-error_message = 'Purchase Org is mandatory'.
      RETURN.
    ENDIF.

    ASSIGN COMPONENT 'PLANT' OF STRUCTURE is_row TO <field>.
    IF sy-subrc = 0 AND <field> IS INITIAL.
      rs_result-is_valid = abap_false.
      rs_result-error_field = 'PLANT'.
      rs_result-error_message = 'Plant is mandatory'.
      RETURN.
    ENDIF.
  ENDMETHOD.

  METHOD zif_ptp_excel_processor~parse_excel_data.
    DATA: lt_data        TYPE STANDARD TABLE OF z_a_ptp_po_excel,
          lt_row_values  TYPE string_table,
          ls_row_data    TYPE z_a_ptp_po_excel,
          ls_row_result  TYPE zif_ptp_excel_processor=>ty_processing_result,
          ls_val_result  TYPE zif_ptp_excel_processor=>ty_validation_result,
          lv_current_row TYPE i,
          lv_max_row     TYPE i,
          lv_col         TYPE i.

    FIELD-SYMBOLS: <output_data> TYPE STANDARD TABLE.

    CLEAR et_results.

    " Find max row number
    LOOP AT it_excel_cells INTO DATA(ls_cell_check).
      IF ls_cell_check-row > lv_max_row.
        lv_max_row = ls_cell_check-row.
      ENDIF.
    ENDLOOP.

    " Get column count
    DATA(lv_column_count) = zif_ptp_excel_processor~get_column_count( ).

    " Process data rows (starting from iv_start_row, default is 2 to skip header)
    DO lv_max_row - iv_start_row + 1 TIMES.
      lv_current_row = sy-index + iv_start_row - 1.
      CLEAR: lt_row_values, ls_row_data, ls_row_result.

      " Collect row values
      DO lv_column_count TIMES.
        lv_col = sy-index.
        READ TABLE it_excel_cells INTO DATA(ls_cell)
          WITH KEY row = lv_current_row col = lv_col.
        IF sy-subrc = 0.
          APPEND ls_cell-value TO lt_row_values.
        ELSE.
          APPEND '' TO lt_row_values.
        ENDIF.
      ENDDO.

      " Skip empty rows
      IF REDUCE abap_bool( INIT empty = abap_true
                           FOR val IN lt_row_values
                           NEXT empty = COND #( WHEN val IS NOT INITIAL
                                                THEN abap_false
                                                ELSE empty ) ) = abap_true.
        CONTINUE.
      ENDIF.

      " Convert row to structure
      zif_ptp_excel_processor~convert_row_to_structure(
        EXPORTING it_row_values = lt_row_values
                  iv_row_number = lv_current_row
        IMPORTING es_data       = ls_row_data
                  es_result     = ls_row_result
      ).

      " Validate mandatory fields if conversion succeeded
      IF ls_row_result-status = zif_ptp_excel_processor=>gc_status-success.
        ls_val_result = zif_ptp_excel_processor~validate_mandatory_fields( is_row = ls_row_data ).
        IF ls_val_result-is_valid = abap_false.
          ls_row_result-status  = zif_ptp_excel_processor=>gc_status-error.
          ls_row_result-message = ls_val_result-error_message.
        ENDIF.
      ENDIF.

      APPEND ls_row_data TO lt_data.
      APPEND ls_row_result TO et_results.
    ENDDO.

    " Assign to output parameter (ANY TABLE)
    ASSIGN et_data TO <output_data>.
    IF sy-subrc = 0.
      <output_data> = lt_data.
    ENDIF.
  ENDMETHOD.


  METHOD zif_ptp_excel_processor~convert_row_to_structure.
    DATA: lv_quantity_dec  TYPE p LENGTH 13 DECIMALS 3,
          lv_net_price_dec TYPE p LENGTH 15 DECIMALS 2,
          lv_manual_price  TYPE p LENGTH 15 DECIMALS 2,
          lv_index         TYPE i.

    FIELD-SYMBOLS: <data>  TYPE z_a_ptp_po_excel,
                   <field> TYPE any.

    CLEAR: es_data, es_result.

    " Try to assign es_data to typed structure
    ASSIGN es_data TO <data>.
    IF sy-subrc <> 0.
      es_result-row_number = iv_row_number.
      es_result-status     = zif_ptp_excel_processor=>gc_status-error.
      es_result-message    = |Row { iv_row_number }: Invalid data structure type|.
      RETURN.
    ENDIF.

    es_result-row_number = iv_row_number.
    es_result-status     = zif_ptp_excel_processor=>gc_status-success.

    LOOP AT it_row_values ASSIGNING FIELD-SYMBOL(<value>).
      lv_index = sy-tabix.

      CASE lv_index.
        WHEN 1.  <data>-variant_material       = <value>.
        WHEN 2.  <data>-material_type          = <value>.
        WHEN 3.  <data>-merchandise_category   = <value>.
        WHEN 4.  <data>-brand                  = <value>.
        WHEN 5.  <data>-country_of_origin      = <value>.
        WHEN 6.  <data>-remaining_shelf_life   = <value>.
        WHEN 7.  <data>-serialization_required = <value>.
        WHEN 8.  <data>-serial_no_profile      = <value>.
        WHEN 9.  <data>-description            = <value>.
        WHEN 10. <data>-hierarchy_level_1      = <value>.
        WHEN 11. <data>-hierarchy_level_2      = <value>.
        WHEN 12. <data>-hierarchy_level_3      = <value>.
        WHEN 13. <data>-hierarchy_level_4      = <value>.
        WHEN 14. <data>-hierarchy_level_5      = <value>.
        WHEN 15. <data>-hierarchy_level_6      = <value>.
        WHEN 16. <data>-hierarchy_level_7      = <value>.
        WHEN 17. <data>-hierarchy_level_8      = <value>.
        WHEN 18. <data>-hierarchy_level_9      = <value>.
        WHEN 19. <data>-requirement_segment    = <value>.
        WHEN 20. <data>-season_year            = <value>.
        WHEN 21. <data>-season                 = <value>.
        WHEN 22. <data>-season_collection      = <value>.
        WHEN 23. <data>-theme                  = <value>.
        WHEN 24. <data>-supplier               = <value>.
        WHEN 25. <data>-supplier_vpn           = <value>.
        WHEN 26. <data>-ati_vpn                = <value>.
        WHEN 27. <data>-supplier_color         = <value>.
        WHEN 28. <data>-supplier_size          = <value>.
        WHEN 29. <data>-ati_color              = <value>.
        WHEN 30. <data>-ati_size               = <value>.
        WHEN 31. <data>-ean                    = <value>.
        WHEN 32. <data>-assortment             = <value>.
        WHEN 33.
          TRY.
              lv_net_price_dec = <value>.
              <data>-net_price = lv_net_price_dec.
            CATCH cx_sy_conversion_no_number.
              es_result-status  = zif_ptp_excel_processor=>gc_status-error.
              es_result-message = |Row { iv_row_number }: Invalid net price value "{ <value> }"|.
          ENDTRY.
        WHEN 34. <data>-document_type          = <value>.
        WHEN 35. <data>-purchase_org           = <value>.
        WHEN 36. <data>-purchase_group         = <value>.
        WHEN 37. <data>-item_category          = <value>.
        WHEN 38. <data>-plant                  = <value>.
        WHEN 39.
          TRY.
              lv_quantity_dec = <value>.
              <data>-quantity = lv_quantity_dec.
            CATCH cx_sy_conversion_no_number.
              es_result-status  = zif_ptp_excel_processor=>gc_status-error.
              es_result-message = |Row { iv_row_number }: Invalid quantity value "{ <value> }"|.
          ENDTRY.
        WHEN 40. <data>-reference_po           = <value>.
        WHEN 41. <data>-oc_reference           = <value>.
        WHEN 42.
          TRY.
              lv_manual_price = <value>.
              <data>-manual_net_price = lv_manual_price.
            CATCH cx_sy_conversion_no_number.
              es_result-status  = zif_ptp_excel_processor=>gc_status-error.
              es_result-message = |Row { iv_row_number }: Invalid manual net price "{ <value> }"|.
          ENDTRY.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_ptp_excel_processor~process_upload.
    DATA: lr_excel_data  TYPE REF TO data,
          lt_excel_cells TYPE zif_ptp_excel_processor=>tt_excel_cells,
          lv_current_row TYPE i,
          lv_col         TYPE i.

    FIELD-SYMBOLS: <lt_excel_raw> TYPE STANDARD TABLE.

    CLEAR et_results.

    " Step 1: Extract Excel data
    TRY.
        zcl_ca_extract_excel_data=>get_raw_itab_data(
          EXPORTING iv_ricef_id = 'PTP-E0002'
                    iv_file_id  = iv_file_id
          IMPORTING er_raw_data = lr_excel_data ).

        ASSIGN lr_excel_data->* TO <lt_excel_raw>.
        IF sy-subrc <> 0 OR <lt_excel_raw> IS INITIAL.
          APPEND VALUE #( row_number = 0
                          status     = zif_ptp_excel_processor=>gc_status-error
                          message    = 'Failed to extract Excel data or file is empty' ) TO et_results.
          RETURN.
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        APPEND VALUE #( row_number = 0
                        status     = zif_ptp_excel_processor=>gc_status-error
                        message    = |Excel extraction error: { lx_error->get_text( ) }| ) TO et_results.
        RETURN.
    ENDTRY.

    " Step 2: Convert raw data to cell structure
    LOOP AT <lt_excel_raw> ASSIGNING FIELD-SYMBOL(<row>).
      lv_current_row = sy-tabix.
      lv_col = 0.
      DO.
        lv_col = lv_col + 1.
        ASSIGN COMPONENT lv_col OF STRUCTURE <row> TO FIELD-SYMBOL(<cell>).
        IF sy-subrc <> 0. EXIT. ENDIF.
        APPEND VALUE #( row = lv_current_row col = lv_col value = <cell> ) TO lt_excel_cells.
      ENDDO.
    ENDLOOP.

    " Step 3: Validate headers
    DATA(ls_header_result) = zif_ptp_excel_processor~validate_headers(
      it_excel_cells = lt_excel_cells
      iv_header_row  = 1 ).

    IF ls_header_result-is_valid = abap_false.
      APPEND VALUE #( row_number = 1
                      status     = zif_ptp_excel_processor=>gc_status-error
                      message    = ls_header_result-error_message ) TO et_results.
      RETURN.
    ENDIF.

    " Step 4: Delegate parsing to parse_excel_data
    DATA: lt_data TYPE STANDARD TABLE OF z_a_ptp_po_excel.

    zif_ptp_excel_processor~parse_excel_data(
      EXPORTING it_excel_cells = lt_excel_cells
                iv_start_row   = 2
      IMPORTING et_data        = lt_data
                et_results     = et_results ).

    " Create reference for output
    CREATE DATA er_data LIKE lt_data.
    ASSIGN er_data->* TO FIELD-SYMBOL(<output_data>).
    <output_data> = lt_data.
  ENDMETHOD.


ENDCLASS.

