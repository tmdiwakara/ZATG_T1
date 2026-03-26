CLASS lhc_retobdelivery DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR retobdelivery RESULT result.

    METHODS updateawbnoflag FOR MODIFY
      IMPORTING keys FOR ACTION retobdelivery~updateawbnoflag RESULT result.

ENDCLASS.

CLASS lhc_retobdelivery IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD updateawbnoflag.

    DATA: lv_ret_del TYPE vbeln_vl.

    " Loop through each key passed in the action call
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<fs_key>).

      DATA(lv_delivery) = <fs_key>-%param-deliverydocument.
      DATA(lv_flag) = <fs_key>-%param-newflagvalue.

      " Call Return Delivery Update & Z table Utilize flag update
      zcl_otc_ret_delivery=>update_delivery(
       iv_delvery = lv_delivery
       iv_flag    = lv_flag
      ).

      " Populate result table
      result = VALUE #( BASE result ( ) ).

    ENDLOOP.


  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_ret_delivery DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_ret_delivery IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
