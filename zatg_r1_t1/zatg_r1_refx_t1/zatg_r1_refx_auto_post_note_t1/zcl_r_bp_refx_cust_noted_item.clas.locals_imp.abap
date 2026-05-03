CLASS lhc_z_r_refx_cust_noted_item DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING REQUEST requested_authorizations FOR z_r_refx_cust_noted_item RESULT result.

    METHODS PostNotedItem FOR MODIFY
        IMPORTING keys FOR ACTION z_r_refx_cust_noted_item~PostNotedItem RESULT result.

ENDCLASS.

CLASS lhc_z_r_refx_cust_noted_item IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD PostNotedItem.

    DATA: lt_out      TYPE STANDARD TABLE OF z_ce_refx_cust_noted_item,
          ls_input    TYPE ZREFXCUSTNOTEDITEM_S,
          lt_input    TYPE TABLE OF ZREFXCUSTNOTEDITEM_S,
          lo_rapquery TYPE REF TO if_rap_query_provider.

    DATA(lo_postitem) = NEW ZCL_REFX_CUSTOMER_NOTED_ITEMS(  ).

    lt_input = CORRESPONDING #( keys[ 1 ]-%param-formdata MAPPING AccountNumber = AccountNumber ).
    lo_postitem->post_noted_items(  EXPORTING lt_intab = lt_input
                                    IMPORTING es_message = DATA(lv_message)
                                              et_message = DATA(lt_message) ).

LOOP AT lt_message into data(ls_message).
result = VALUE #( BASE result ( %cid = keys[ 1 ]-%cid %param = VALUE #( RetMessage = ls_message-message ) ) ) .
ENDLOOP.

*result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( RetMessage = lv_message ) ) ) .

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_refx_cust_noted_item DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_refx_cust_noted_item IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
