CLASS lhc_physicalinv DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR PhysicalInv RESULT result.
    METHODS updateinv FOR MODIFY
      IMPORTING keys FOR ACTION physicalinv~updateinv.

ENDCLASS.

CLASS lhc_physicalinv IMPLEMENTATION.
  ##NEEDED
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD updateInv.
    DATA lt_items_list      TYPE zif_ret_bapi_matphysinv_count=>gty_items.
    DATA lt_json_list       TYPE zif_ret_bapi_matphysinv_count=>gty_json_dt.
    DATA lt_constant_dt     TYPE zif_ret_bapi_matphysinv_count=>gty_constant_dt.
    DATA lv_fpath           TYPE string.

*implement the new class to get the data from Constant table
    DATA(lo_constant_dt) = zcl_ret_factory_class_count=>create_instance( )->read_constnat_dt(
                                                                           EXPORTING
                                                                             iv_ricef_id     = 'SO-IB-I0002'  " WRICEF number
                                                                             iv_propname     = 'PATH'
                                                                           IMPORTING
                                                                             et_constant_dt  = lt_constant_dt        "returning the constant table entries
                                                                         ).
    IF sy-subrc <> 0 AND lt_constant_dt IS NOT INITIAL.
    ELSE.
*    reading the file path
      DATA(ls_constant_dt) = VALUE #( lt_constant_dt[ PropName1 = 'FILE' ] OPTIONAL ) .

      IF ls_constant_dt-PropertyVal1 IS INITIAL.
*        MESSAGE E000(ZATG_RTR).
      ELSE.
*reading JSON file and getting the its data
        lv_fpath = ls_constant_dt-PropertyVal1.
        DATA(lo_json_data) = zcl_ret_factory_class_count=>create_instance( )->get_inv_data(
                                                                               EXPORTING
                                                                                 iv_fpath  = lv_fpath " '/usr/sap/tmp'  "File location in AL11
                                                                                 it_constant_dt   = lt_constant_dt
                                                                                IMPORTING
                                                                                 et_json_data = lt_items_list        "returning the inventory data
                                                                                 et_constant_dt   = lt_constant_dt
                                                                               ).
        IF lt_items_list IS NOT INITIAL.
          DATA(lo_inv_update) = zcl_ret_factory_class_count=>create_instance( )->inventory_update(
                                                                                    EXPORTING
*                                                                                      wa_header        = VALUE zif_ret_bapi_matphysinv_count=>lty_header( fisyear = '2025' phyinno = '0100000002' )
                                                                                      it_items = lt_items_list
                                                                                      it_constant_dt   = lt_constant_dt
                                                                                      ).
        ENDIF.

      ENDIF.
    ENDIF.


  ENDMETHOD.

ENDCLASS.

*CLASS lhc_PhysicalInv DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
*
**    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
**      IMPORTING keys REQUEST requested_authorizations FOR PhysicalInv RESULT result.
*ENDCLASS.
*
*CLASS lhc_PhysicalInv IMPLEMENTATION.
**  METHOD get_instance_authorizations.
**  ENDMETHOD.
*ENDCLASS.

CLASS lcl_Z_R_RTL_PHY_INV_COUNT DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
*    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lcl_Z_R_RTL_PHY_INV_COUNT IMPLEMENTATION.
  ##NEEDED
  METHOD save_modified.
*    DATA lt_items_list      TYPE zif_ret_bapi_matphysinv_count=>lty_items.
*    DATA lt_json_list       TYPE zif_ret_bapi_matphysinv_count=>lty_json_dt.
*    DATA lt_constant_dt     TYPE zif_ret_bapi_matphysinv_count=>lty_constant_dt.
*    DATA iv_fpath           TYPE string.
*
**implement the new class to get the data from Constant table
*    DATA(lo_constant_dt) = zcl_ret_factory_class_count=>create_instance( )->read_constnat_dt(
*                                                                           EXPORTING
*                                                                             iv_ricef_id     = 'SO-IB-I0002'  " WRICEF number
*                                                                             iv_process_code = 'PHY_INV_IN'   " Process Code
*                                                                             iv_propname     = 'PATH'
*                                                                           IMPORTING
*                                                                             lt_constant_dt  = lt_constant_dt        "returning the constant table entries
*                                                                         ).
*    IF sy-subrc <> 0 AND lt_constant_dt IS NOT INITIAL.
*    ELSE.
**    reading the file path
*      DATA(lw_constant_dt) = VALUE #( lt_constant_dt[ propname = 'FILE' ] OPTIONAL ) .
*
*      IF lw_constant_dt-propertyval IS INITIAL.
**        MESSAGE E000(ZATG_RTR).
*      ELSE.
**reading JSON file and getting the its data
*        iv_fpath = lw_constant_dt-propertyval.
*        DATA(lo_json_data) = zcl_ret_factory_class_count=>create_instance( )->get_inv_data(
*                                                                               EXPORTING
*                                                                                 iv_fpath  = iv_fpath " '/usr/sap/tmp'  "File location in AL11
*                                                                                 it_constant_dt   = lt_constant_dt
*                                                                                IMPORTING
*                                                                                 lt_json_data = lt_items_list        "returning the inventory data
*                                                                                 et_constant_dt   = lt_constant_dt
*                                                                               ).
*        IF lt_items_list IS NOT INITIAL.
*          DATA(lo_inv_update) = zcl_ret_factory_class_count=>create_instance( )->inventory_update(
*                                                                                    EXPORTING
*                                                                                      wa_header        = VALUE zif_ret_bapi_matphysinv_count=>lty_header( fisyear = '2025' phyinno = '0100000002' )
*                                                                                      lt_items = lt_items_list
*                                                                                      lt_constant_dt   = lt_constant_dt
*                                                                                      ).
*        ENDIF.
*
*      ENDIF.
*    ENDIF.

*  ENDMETHOD.

*  METHOD cleanup_finalize.
*
  ENDMETHOD.

ENDCLASS.
