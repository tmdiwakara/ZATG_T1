CLASS lhc_z_r_otc_return_magento DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR returnmagento RESULT result.

    METHODS calculaterefund FOR MODIFY
      IMPORTING keys FOR ACTION returnmagento~calculaterefund RESULT result.

ENDCLASS.

CLASS lhc_z_r_otc_return_magento IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD calculaterefund.

    DATA : lv_cmrno      TYPE vbeln_nach,
           lt_detail_des TYPE zotc_detail_des,
           lv_rmano      TYPE bstkd,
           lv_cusordno   TYPE bstkd.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).
      lv_cmrno =   <lf_key>-%param-cmrno.
    ENDLOOP.

    DATA(lo_calculate_refund) = NEW zcl_otc_calculate_refund(  ).

    CALL METHOD lo_calculate_refund->calcualaterefund_magento
      EXPORTING
        iv_cmrno      = lv_cmrno
      IMPORTING
        et_detail_des = lt_detail_des
        ev_rmano      = lv_rmano
        ev_cusordno   = lv_cusordno.

    result = VALUE #( (  %cid = keys[ 1 ]-%cid %param = VALUE #( detaildescription = CORRESPONDING #(  lt_detail_des )
                                                                  rmano = lv_rmano
                                                                  customerorderno =  lv_cusordno ) )  ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_return_magento DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_return_magento IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
