CLASS zcl_po_layout_cogroup DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      BEGIN OF gty_field_visibility,
        field_name   TYPE string,
        brand        TYPE abap_boolean,
        project      TYPE abap_boolean,
        projectno    TYPE abap_boolean,
        sitecontract TYPE abap_boolean,
        prno         TYPE abap_boolean,
        barcode      TYPE abap_boolean,
        hscode       TYPE abap_boolean,
        vpn          TYPE abap_boolean,
        size         TYPE abap_boolean,
        colour       TYPE abap_boolean,
        qty          TYPE abap_boolean,
        authorized   TYPE abap_boolean,
        signature    TYPE abap_boolean,
        datetime     TYPE abap_boolean,
        gtc          TYPE abap_boolean,
        po_requestor TYPE abap_boolean,
      END OF gty_field_visibility .
    TYPES:
      gtt_fields TYPE STANDARD TABLE OF  gty_field_visibility.

    CONSTANTS gc_retail TYPE string VALUE 'RETAIL' ##NO_TEXT.
    CONSTANTS gc_ate TYPE string VALUE 'ATE' ##NO_TEXT.
    CONSTANTS gc_ats TYPE string VALUE 'ATS' ##NO_TEXT.
    CONSTANTS gc_aati TYPE string VALUE 'AATI' ##NO_TEXT.
    CONSTANTS gc_swisslog TYPE string VALUE 'SWISSLOG' ##NO_TEXT.
    CONSTANTS gc_nonstock TYPE string VALUE 'NONSTOCK' ##NO_TEXT.

    METHODS: load_field_mapping EXPORTING !et_fields TYPE gtt_fields .
  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_PO_LAYOUT_COGROUP IMPLEMENTATION.


  METHOD load_field_mapping.
*&---------------------------------------------------------------------*
*& Title        :  Loading Field for to display/hide in PDF PO
*& Item Ref     :  PTP-F0001
*& Date         :  02/06/2025
*& Author       :  KarthikM / TM6382
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
    et_fields = VALUE #( ( field_name = gc_retail brand = abap_true barcode = abap_true vpn = abap_true size = abap_true
                           colour = abap_true qty = abap_true signature = abap_true )
                          ( field_name = gc_ate  project = abap_true projectno = abap_true
                                                sitecontract = abap_true prno = abap_true
                                                hscode = abap_true qty = abap_true authorized = abap_true
                                                signature = abap_true datetime = abap_true  )
                          ( field_name = gc_ats  project = abap_true projectno = abap_true
                                                sitecontract = abap_true prno = abap_true
                                                qty = abap_true authorized = abap_true
                                                signature = abap_true  datetime = abap_true gtc = abap_true  )
                          ( field_name = gc_aati  project = abap_true projectno = abap_true sitecontract = abap_true
                                                prno = abap_true  hscode = abap_true signature = abap_true  qty = abap_true )
                          ( field_name = gc_swisslog prno = abap_true  authorized = abap_true
                                                signature = abap_true  qty = abap_true )
                           ( field_name = gc_nonstock prno = abap_true  qty = abap_true  signature = abap_true po_requestor = abap_true  )
     ).

  ENDMETHOD.
ENDCLASS.
