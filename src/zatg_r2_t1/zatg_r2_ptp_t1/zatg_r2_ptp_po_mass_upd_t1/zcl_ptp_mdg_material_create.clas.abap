CLASS zcl_ptp_mdg_material_create DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES zif_ptp_mdg_material_create .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ptp_mdg_material_create IMPLEMENTATION.


   METHOD zif_ptp_mdg_material_create~check_material_exists.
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

  METHOD zif_ptp_mdg_material_create~validate_mdg_mandatory_fields.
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

    " 11. Hierarchy Level 1 (MANDATORY)
    IF is_excel_row-hierarchy_level_1 IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'HIERARCHY_LEVEL_1'.
      ev_error_message = 'Hierarchy Level 1 (O/A Relevance) is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 12. Hierarchy Level 9 (MANDATORY)
    IF is_excel_row-hierarchy_level_9 IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'HIERARCHY_LEVEL_9'.
      ev_error_message = 'Hierarchy Level 9 is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 13. Season Year (MANDATORY)
    IF is_excel_row-season_year IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'SEASON_YEAR'.
      ev_error_message = 'Season Year is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 14. Season (MANDATORY)
    IF is_excel_row-season IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'SEASON'.
      ev_error_message = 'Season is mandatory for MDG'.
      RETURN.
    ENDIF.

    " 15. Collection (MANDATORY)
    IF is_excel_row-season_collection IS INITIAL.
      ev_is_valid = abap_false.
      ev_error_field = 'COLLECTION'.
      ev_error_message = 'Collection is mandatory for MDG'.
      RETURN.
    ENDIF.
  ENDMETHOD.

  METHOD zif_ptp_mdg_material_create~create_materials.
    DATA lo_mdg_handler TYPE REF TO zcl_ptp_mdm_handler.
    CREATE OBJECT lo_mdg_handler.

    lo_mdg_handler->send_to_mdg(
      EXPORTING
        it_input  = it_input
      IMPORTING
        et_output = et_output
        et_return = et_return ).
  ENDMETHOD.

  METHOD zif_ptp_mdg_material_create~map_mdg_response.

    DATA: lt_mdg_errors_by_row TYPE SORTED TABLE OF zptppomdgoutput_s
            WITH NON-UNIQUE KEY row_number.
    DATA: lv_found TYPE abap_boolean.

    " First pass - Process SUCCESS and ERROR outputs differently
    LOOP AT it_mdg_output ASSIGNING FIELD-SYMBOL(<mdg_out>).

      IF <mdg_out>-mdg_status = 'S' OR <mdg_out>-mdg_status = 'SUCCESS'.
        " SUCCESS CASE: Match by VPN + Size + Color + Plant

        " Match 1: ATI VPN + ATI Size + ATI Color + Plant
        LOOP AT ct_excel_enriched ASSIGNING FIELD-SYMBOL(<enriched_mdg>)
          WHERE vpn       = <mdg_out>-ati_vpn
            AND ati_size  = <mdg_out>-ati_size
            AND ati_color = <mdg_out>-ati_color
            AND plant     = <mdg_out>-assortment.
          lv_found = abap_true.
          EXIT.
        ENDLOOP.

        " Match 2: Supplier VPN + Supplier Size + Supplier Color + Plant
        IF lv_found = abap_false.
          LOOP AT ct_excel_enriched ASSIGNING <enriched_mdg>
            WHERE vpn            = <mdg_out>-supplier_vpn
              AND supplier_size  = <mdg_out>-supplier_size
              AND supplier_color = <mdg_out>-supplier_color
              AND plant          = <mdg_out>-assortment.
            lv_found = abap_true.
            EXIT.
          ENDLOOP.
        ENDIF.

        IF lv_found = abap_true.
          DATA(lv_mdg_material_exists) = zif_ptp_mdg_material_create~check_material_exists(
            iv_material = |{ <mdg_out>-variant_material_mdg ALPHA = IN WIDTH = 18 }| ).

          IF lv_mdg_material_exists = abap_true.
            <enriched_mdg>-material = <mdg_out>-variant_material_mdg.
            <enriched_mdg>-message = |Material { <mdg_out>-variant_material_mdg } created via MDG|.
            <enriched_mdg>-status = 'S'.
            <enriched_mdg>-mdg_result = |Material { <mdg_out>-variant_material_mdg } created|.
          ELSE.
            <enriched_mdg>-status = 'E'.
            <enriched_mdg>-field_name = 'MDG'.
            <enriched_mdg>-process_flag = abap_false.
            <enriched_mdg>-message = |Material { <mdg_out>-variant_material } not found in system after MDG creation|.
            <enriched_mdg>-mdg_result = <enriched_mdg>-message.
          ENDIF.
        ENDIF.

      ELSE.
        " ERROR CASE: Collect for consolidation
        INSERT <mdg_out> INTO TABLE lt_mdg_errors_by_row.
      ENDIF.

      CLEAR: lv_found.
    ENDLOOP.

    " Second pass - Consolidate ERROR messages by row_number
    IF lt_mdg_errors_by_row IS NOT INITIAL.
      LOOP AT lt_mdg_errors_by_row ASSIGNING <mdg_out>
        GROUP BY ( row_number = <mdg_out>-row_number )
        ASSIGNING FIELD-SYMBOL(<mdg_group>).

        READ TABLE ct_excel_enriched WITH KEY row_number = <mdg_group>-row_number
          ASSIGNING <enriched_mdg>.
        CHECK sy-subrc = 0.

        DATA: lv_consolidated_mdg_msg TYPE string.
        CLEAR lv_consolidated_mdg_msg.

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

        IF lv_consolidated_mdg_msg IS INITIAL.
          lv_consolidated_mdg_msg = |MDG creation failed for row { <mdg_group>-row_number }|.
        ENDIF.

        <enriched_mdg>-status = 'E'.
        <enriched_mdg>-field_name = 'MDG'.
        <enriched_mdg>-process_flag = abap_false.
        <enriched_mdg>-message = lv_consolidated_mdg_msg.
        <enriched_mdg>-mdg_result = lv_consolidated_mdg_msg.
      ENDLOOP.
    ENDIF.

    " Third pass - Handle missing MDG responses (assume valid)
    LOOP AT it_mdg_input ASSIGNING FIELD-SYMBOL(<mdg_input_check>).
      DATA(lv_response_found) = abap_false.

      READ TABLE ct_excel_enriched TRANSPORTING NO FIELDS
        WITH KEY row_number = <mdg_input_check>-row_number.
      IF sy-subrc = 0.
        READ TABLE it_mdg_output TRANSPORTING NO FIELDS
          WITH KEY row_number = <mdg_input_check>-row_number.
        IF sy-subrc = 0.
          lv_response_found = abap_true.
        ELSE.
          LOOP AT it_mdg_output TRANSPORTING NO FIELDS
            WHERE ( mdg_status = 'S' OR mdg_status = 'SUCCESS' )
              AND ( ati_vpn = <mdg_input_check>-ati_vpn OR supplier_vpn = <mdg_input_check>-supplier_vpn )
              AND assortment = <mdg_input_check>-plant.
            lv_response_found = abap_true.
            EXIT.
          ENDLOOP.
        ENDIF.
      ENDIF.

      IF lv_response_found = abap_false.
        READ TABLE ct_excel_enriched WITH KEY row_number = <mdg_input_check>-row_number
          ASSIGNING FIELD-SYMBOL(<enriched_no_resp>).
        IF sy-subrc = 0.
          <enriched_no_resp>-status = 'I'.
          <enriched_no_resp>-message = |Material { <mdg_input_check>-variant_material } - MDG Validation Passed|.
          <enriched_no_resp>-mdg_result = 'MDG Validation Passed'.
          <enriched_no_resp>-material = |{ <mdg_input_check>-variant_material ALPHA = IN WIDTH = 18 }|.
        ENDIF.
      ENDIF.

      CLEAR lv_response_found.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
