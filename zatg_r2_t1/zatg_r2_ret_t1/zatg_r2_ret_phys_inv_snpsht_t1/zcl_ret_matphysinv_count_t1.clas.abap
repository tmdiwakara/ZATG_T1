*&---------------------------------------------------------------------*
*& Enhancement ZCL_RET_MATPHYSINV_COUNT_T1.                            *
*&---------------------------------------------------------------------*
*& Title        :  The class in Tier 1 is defined to call the factory
*&                 class in tier 2.
*& Item Ref     :  RICEF ATG-TSD-RETSO_SO-IB-I0002
*& Date         :  03/06/2025
*& Author       :  Janaka Weerasuriya / TM6536
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

CLASS zcl_ret_matphysinv_count_t1 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ret_matphysinv_count_t1 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA lt_items_list      TYPE zif_ret_bapi_matphysinv_count=>gty_items.
    DATA lt_json_list       TYPE zif_ret_bapi_matphysinv_count=>gty_json_dt.
    DATA lt_constant_dt     TYPE zif_ret_bapi_matphysinv_count=>gty_constant_dt.
    DATA lv_fpath           TYPE string.

* Implement the new class to get the data from Constant table
    DATA(lo_constant_dt) = zcl_ret_factory_class_count=>create_instance( )->read_constnat_dt(
                                                                           EXPORTING
                                                                             iv_ricef_id     = zcl_atg_ret_constants=>gc_ricef_id  " WRICEF number
                                                                             iv_propname     = zcl_atg_ret_constants=>gc_path
                                                                           IMPORTING
                                                                             et_constant_dt  = lt_constant_dt ).       "returning the constant table entries

    IF sy-subrc <> 0 AND lt_constant_dt IS NOT INITIAL.
    ELSE.
* Reading the file path
      DATA(ls_constant_dt) = VALUE #( lt_constant_dt[ PropName1 = zcl_atg_ret_constants=>gc_file ] OPTIONAL ) .
      IF ls_constant_dt-PropertyVal1 IS INITIAL.
*        MESSAGE E000(ZATG_RTR).
      ELSE.
* Reading JSON file and getting the its data
        lv_fpath = ls_constant_dt-PropertyVal1.
        DATA(lo_json_data) = zcl_ret_factory_class_count=>create_instance( )->get_inv_data(
                                                                               EXPORTING
                                                                                 iv_fpath  = lv_fpath "  "File location in AL11
                                                                                 it_constant_dt   = lt_constant_dt
                                                                                IMPORTING
                                                                                 et_json_data = lt_items_list        "returning the inventory data
                                                                                 et_constant_dt   = lt_constant_dt ).

        IF lt_items_list IS NOT INITIAL.
* Calling the method to update the counted inventory data
          DATA(lo_inv_update) = zcl_ret_factory_class_count=>create_instance( )->inventory_update(
                                                                                   EXPORTING
                                                                                     it_items         = lt_items_list
                                                                                     it_constant_dt   = lt_constant_dt ).
        ENDIF.

      ENDIF.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
