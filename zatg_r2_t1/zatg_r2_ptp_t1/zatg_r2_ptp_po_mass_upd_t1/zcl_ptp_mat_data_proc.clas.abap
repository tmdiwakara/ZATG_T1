CLASS zcl_ptp_mat_data_proc DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_ptp_mat_data_proc.

    CLASS-METHODS get_instance
      RETURNING
        VALUE(ro_instance) TYPE REF TO zif_ptp_mat_data_proc.

  PRIVATE SECTION.
    METHODS consolidate_error_messages
      IMPORTING
        it_messages           TYPE bapirettab
        iv_row_number         TYPE i
      RETURNING
        VALUE(rv_message)     TYPE string.

ENDCLASS.

CLASS zcl_ptp_mat_data_proc IMPLEMENTATION.

  METHOD get_instance.
    ro_instance = NEW zcl_ptp_mat_data_proc( ).
  ENDMETHOD.

  METHOD zif_ptp_mat_data_proc~check_material_exists.

    rv_exists = abap_false.

    " Strategy 1: Check by Material Number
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

    " Strategy 2: Check by EAN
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

  METHOD zif_ptp_mat_data_proc~validate_mandatory_fields.

    rs_validation-is_valid = abap_true.

    " Assign to generic field symbol for dynamic access
    FIELD-SYMBOLS: <row> TYPE any,
                   <field> TYPE any.

    ASSIGN is_excel_row TO <row>.

    " Define mandatory field checks
    DATA: lt_checks TYPE TABLE OF string.
    lt_checks = VALUE #(
      ( |MATERIAL_TYPE| ) ( |MERCHANDISE_CATEGORY| ) ( |BRAND| )
      ( |EAN| ) ( |ASSORTMENT| ) ( |SUPPLIER| ) ( |NET_PRICE| )
      ( |PURCHASE_ORG| ) ( |PLANT| ) ( |HIERARCHY_LEVEL_1| )
      ( |HIERARCHY_LEVEL_9| ) ( |SEASON_YEAR| ) ( |SEASON| )
      ( |SEASON_COLLECTION| )
    ).

    LOOP AT lt_checks INTO DATA(lv_field_name).
      ASSIGN COMPONENT lv_field_name OF STRUCTURE <row> TO <field>.
      IF sy-subrc = 0 AND <field> IS INITIAL.
        rs_validation-is_valid = abap_false.
        rs_validation-error_field = lv_field_name.
        rs_validation-error_message = |{ lv_field_name } is mandatory for MDG|.
        RETURN.
      ENDIF.
    ENDLOOP.

    " VPN check: at least one of Supplier VPN or ATI VPN
    ASSIGN COMPONENT 'SUPPLIER_VPN' OF STRUCTURE <row> TO FIELD-SYMBOL(<svpn>).
    ASSIGN COMPONENT 'ATI_VPN' OF STRUCTURE <row> TO FIELD-SYMBOL(<avpn>).
    IF sy-subrc = 0 AND <svpn> IS INITIAL AND <avpn> IS INITIAL.
      rs_validation-is_valid = abap_false.
      rs_validation-error_field = 'SUPPLIER_VPN, ATI_VPN'.
      rs_validation-error_message = 'Either Supplier VPN or ATI VPN is mandatory for MDG'.
    ENDIF.

  ENDMETHOD.

  METHOD zif_ptp_mat_data_proc~create_materials.
    "----------------------------------------------------------------------
    " Calls the actual MDG service (HTTP/RFC) to create materials
    " Encapsulates all MDG communication logic
    "----------------------------------------------------------------------

    CLEAR et_mdg_output.

    " Build MDG request payload from it_mdg_input
    " Call MDG service (existing logic from PHASE 2)
    DATA(lo_mdg_caller) = NEW zcl_ptp_mdm_handler( ).

    lo_mdg_caller->send_to_mdg(
      EXPORTING
        it_input  = corresponding #( it_mdg_input )
      IMPORTING
        et_output = data(lt_mdg_output)
    ).

    et_mdg_output = corresponding #( lt_mdg_output ).

  ENDMETHOD.

  METHOD zif_ptp_mat_data_proc~map_mdg_response.
    "----------------------------------------------------------------------
    " Maps MDG responses back to input rows
    " Categorizes into success, error, and no-response
    "----------------------------------------------------------------------

    CLEAR: et_success, et_errors, et_no_response.

    " Process each MDG output
    LOOP AT it_mdg_output ASSIGNING FIELD-SYMBOL(<output>).
      IF <output>-mdg_status = 'S' OR <output>-mdg_status = 'SUCCESS'.
        APPEND <output> TO et_success.
      ELSE.
        APPEND <output> TO et_errors.
      ENDIF.
    ENDLOOP.

    " Find inputs with no response
    LOOP AT it_mdg_input ASSIGNING FIELD-SYMBOL(<input>).
      DATA(lv_found) = abap_false.

      " Check by row_number
      READ TABLE it_mdg_output TRANSPORTING NO FIELDS
        WITH KEY row_number = <input>-row_number.
      IF sy-subrc = 0.
        lv_found = abap_true.
      ELSE.
        " Check by VPN/Plant match in success responses
        LOOP AT it_mdg_output TRANSPORTING NO FIELDS
          WHERE ( mdg_status = 'S' OR mdg_status = 'SUCCESS' )
            AND ( ati_vpn = <input>-ati_vpn OR supplier_vpn = <input>-supplier_vpn )
            AND assortment = <input>-plant.
          lv_found = abap_true.
          EXIT.
        ENDLOOP.
      ENDIF.

      IF lv_found = abap_false.
        APPEND <input> TO et_no_response.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD consolidate_error_messages.

    DATA: lv_temp TYPE string.

    LOOP AT it_messages ASSIGNING FIELD-SYMBOL(<msg>) WHERE type = 'E'.
      lv_temp = <msg>-message.
      CONDENSE lv_temp.
      IF lv_temp IS NOT INITIAL.
        IF rv_message IS INITIAL.
          rv_message = lv_temp.
        ELSE.
          rv_message = |{ rv_message }; { lv_temp }|.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF rv_message IS INITIAL.
      rv_message = |MDG creation failed for row { iv_row_number }|.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

