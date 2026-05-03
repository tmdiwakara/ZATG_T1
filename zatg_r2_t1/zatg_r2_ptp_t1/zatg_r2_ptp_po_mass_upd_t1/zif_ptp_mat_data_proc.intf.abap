INTERFACE zif_ptp_mat_data_proc

  PUBLIC.

  TYPES:
    BEGIN OF ty_mdg_input,
      row_number        TYPE i,
      variant_material  TYPE matnr,
      material_type     TYPE mtart,
      merch_category    TYPE string,
      brand             TYPE string,
      country_of_origin TYPE string,
      remaining_shelf_life TYPE string,
      serialization_required TYPE string,
      serial_no_profile TYPE string,
      description       TYPE string,
      hierarchy_level_1 TYPE string,
      hierarchy_level_2 TYPE string,
      hierarchy_level_3 TYPE string,
      hierarchy_level_4 TYPE string,
      hierarchy_level_5 TYPE string,
      hierarchy_level_6 TYPE string,
      hierarchy_level_7 TYPE string,
      hierarchy_level_8 TYPE string,
      hierarchy_level_9 TYPE string,
      requirement_segment TYPE string,
      season_year       TYPE string,
      season            TYPE string,
      season_collection TYPE string,
      theme             TYPE string,
      supplier          TYPE lifnr,
      supplier_vpn      TYPE string,
      ati_vpn           TYPE string,
      supplier_color    TYPE string,
      supplier_size     TYPE string,
      ati_color         TYPE string,
      ati_size          TYPE string,
      ean               TYPE string,
      plant             TYPE werks_d,
      net_price         TYPE bapicurext,
      purchase_org      TYPE ekorg,
    END OF ty_mdg_input,
    tt_mdg_input TYPE STANDARD TABLE OF ty_mdg_input WITH DEFAULT KEY,

    BEGIN OF ty_mdg_output,
      row_number       TYPE i,
      mdg_status       TYPE char1,
      material_number  TYPE matnr,
      ati_vpn          TYPE string,
      supplier_vpn     TYPE string,
      assortment       TYPE string,
      messages         TYPE bapirettab,
    END OF ty_mdg_output,
    tt_mdg_output TYPE STANDARD TABLE OF ty_mdg_output WITH DEFAULT KEY,

    BEGIN OF ty_mdg_validation_result,
      is_valid      TYPE abap_bool,
      error_field   TYPE string,
      error_message TYPE string,
    END OF ty_mdg_validation_result.

  METHODS check_material_exists
    IMPORTING
      iv_material       TYPE matnr OPTIONAL
      iv_ean            TYPE string OPTIONAL
    RETURNING
      VALUE(rv_exists)  TYPE abap_bool.

  METHODS validate_mandatory_fields
    IMPORTING
      is_excel_row          TYPE any
    RETURNING
      VALUE(rs_validation)  TYPE ty_mdg_validation_result.

  METHODS create_materials
    IMPORTING
      it_mdg_input        TYPE tt_mdg_input
    EXPORTING
      et_mdg_output       TYPE tt_mdg_output
    RAISING
      cx_root.

  METHODS map_mdg_response
    IMPORTING
      it_mdg_input   TYPE tt_mdg_input
      it_mdg_output  TYPE tt_mdg_output
    EXPORTING
      et_success     TYPE tt_mdg_output
      et_errors      TYPE tt_mdg_output
      et_no_response TYPE tt_mdg_input.



ENDINTERFACE.
