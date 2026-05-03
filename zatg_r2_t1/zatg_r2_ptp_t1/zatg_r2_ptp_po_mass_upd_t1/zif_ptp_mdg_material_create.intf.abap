INTERFACE zif_ptp_mdg_material_create

  PUBLIC.

  TYPES: BEGIN OF ty_excel_enriched,
           row_number       TYPE int4,
           serial_number    TYPE int4,
           document_type    TYPE bsart,
           vendor           TYPE elifn,
           purch_org        TYPE ekorg,
           purch_group      TYPE ekgrp,
           company_code     TYPE bukrs,
           plant            TYPE werks_d,
           material         TYPE matnr,
           quantity         TYPE menge_d,
           unit_of_measure  TYPE meins,
           item_category    TYPE c LENGTH 1,
           reference_po     TYPE ebeln,
           delivery_date    TYPE d,
           oc_reference     TYPE string,
           manual_net_price TYPE bprei,
           " Derived fields
           net_price        TYPE bprei,
           storage_location TYPE lgort_d,
           " Brand/VPN grouping
           brand            TYPE c LENGTH 4,
           vpn              TYPE c LENGTH 35,
           " MDG matching fields
           color            TYPE c LENGTH 30,
           size             TYPE c LENGTH 30,
           supplier_color   TYPE c LENGTH 30,
           supplier_size    TYPE c LENGTH 30,
           ati_color        TYPE c LENGTH 30,
           ati_size         TYPE c LENGTH 30,
           assortment       TYPE c LENGTH 10,
           " Processing fields
           process_flag     TYPE abap_boolean,
           status           TYPE bapi_mtype,
           message          TYPE bapi_msg,
           field_name       TYPE string,
           mdg_result       TYPE string,
         END OF ty_excel_enriched,

    tt_excel_enriched TYPE STANDARD TABLE OF ty_excel_enriched WITH DEFAULT KEY,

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
      iv_ean            TYPE ean11 OPTIONAL
    RETURNING
      VALUE(rv_exists)  TYPE abap_bool.

  METHODS validate_mandatory_fields
    IMPORTING is_excel_row     TYPE z_a_ptp_po_excel
    EXPORTING ev_is_valid      TYPE abap_boolean
              ev_error_field   TYPE string
              ev_error_message TYPE string.

  METHODS create_materials
    IMPORTING it_input  TYPE zptppomdginput_tt
    EXPORTING et_output TYPE zptppomdgoutput_tt
              et_return TYPE bapirettab.

  METHODS map_mdg_response
    IMPORTING it_mdg_output    TYPE zptppomdgoutput_tt
              it_mdg_input     TYPE zptppomdginput_tt
    CHANGING  ct_excel_enriched TYPE tt_excel_enriched.



ENDINTERFACE.
