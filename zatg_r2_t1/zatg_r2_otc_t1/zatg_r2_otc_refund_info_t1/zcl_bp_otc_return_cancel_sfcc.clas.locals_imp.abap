CLASS lhc_returncancelsfcc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR returncancelsfcc RESULT result.

      METHODS calculaterefund FOR MODIFY
      IMPORTING keys FOR ACTION returncancelsfcc~calculaterefund RESULT result.

ENDCLASS.

CLASS lhc_returncancelsfcc IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD calculaterefund.

   TYPES : BEGIN OF ty_fwditem,
              posnr TYPE posnr,
            END OF ty_fwditem.
    TYPES : tty_fwditem TYPE TABLE of ty_fwditem.

  DATA : lv_cmrno      TYPE vbeln_nach,
         lv_order_no_input    TYPE vbeln_nach,"use for cancel scenario
         lv_order_no TYPE bstkd,
         lv_operation TYPE char13,
         lv_cancel_id  TYPE ZCANCELLATIONID,
         lv_refund_amt TYPE NETWR_AK,
         lv_curr_code  TYPE WAERK,
         lt_prod_ret   TYPE ZOTC_PRODUCT_SFCC,
         lt_ship_ret   TYPE ZOTC_SHIPPING_SFCC,
         ls_fwditem    TYPE ty_fwditem,
         lt_fwditem    TYPE tty_fwditem.

         CONSTANTS : lc_return TYPE char13 VALUE 'RETURN',
                     lc_cancel TYPE char13 VALUE 'CANCEL'.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).

      lv_cmrno =   <lf_key>-%param-cmrno.
      lv_order_no_input =   <lf_key>-%param-orderNo.
      lv_operation =  <lf_key>-%param-Operation.
      LOOP AT <lf_key>-%param-lineitems ASSIGNING FIELD-SYMBOL(<lf_item>).
          ls_fwditem-posnr = <lf_item>-ItemId.
          APPEND ls_fwditem TO lt_fwditem.
      ENDLOOP.


      DATA(lo_calculate_refund) = NEW zcl_otc_calculate_refund(  ).

      if lv_operation = lc_return.

      CALL METHOD lo_calculate_refund->calcualaterefund_sfcc
        EXPORTING
          iv_cmrno      = lv_cmrno
        IMPORTING
          ev_order_no   = lv_order_no
          ev_cancel_id  = lv_cancel_id
          ev_refund_amt = lv_refund_amt
          ev_curr_code  = lv_curr_code
          et_prod_ret   = lt_prod_ret
          et_ship_ret   = lt_ship_ret.

     ELSEIF (  lv_operation = lc_cancel ).



     CALL METHOD lo_calculate_refund->cancellation_sfcc
       EXPORTING
         iv_fwdordno      = lv_order_no_input
         it_fwditem       = lt_fwditem
       IMPORTING
         ev_order_no   = lv_order_no
         ev_cancel_id  = lv_cancel_id
         ev_refund_amt = lv_refund_amt
         ev_curr_code  = lv_curr_code
         et_product    = lt_prod_ret
         et_shipping   = lt_ship_ret.


  ENDIF.


    ENDLOOP.
    result = VALUE #( (  %cid = keys[ 1 ]-%cid %param = VALUE #(
                                                                    OrderNo = lv_order_no
                                                                    CancellationId = lv_cancel_id
                                                                    RefundAmount = lv_refund_amt
                                                                    CurrencyCode = lv_curr_code
                                                                    productitems =  CORRESPONDING #(  lt_prod_ret )
                                                                    shippingitems =  CORRESPONDING #(  lt_ship_ret )
                                                                    ) )  ).



  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_return_cancel_sfcc DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_return_cancel_sfcc IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
