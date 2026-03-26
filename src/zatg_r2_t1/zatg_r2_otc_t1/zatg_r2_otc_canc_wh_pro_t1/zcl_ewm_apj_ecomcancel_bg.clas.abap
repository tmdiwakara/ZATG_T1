CLASS zcl_ewm_apj_ecomcancel_bg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EWM_APJ_ECOMCANCEL_BG IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.

    CONSTANTS: lc_param_text      TYPE  c LENGTH 255 VALUE 'Date'.

    et_parameter_def = VALUE #( ( selname = 'P_DATE'
                                  kind = if_apj_dt_exec_object=>parameter
                                  datatype = 'D'
                                  length = 8
                                  param_text = lc_param_text "'Date'
                                  changeable_ind = abap_true ) ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    TYPES: BEGIN OF lty_order_types,
             ordertype TYPE auart,
           END OF lty_order_types.

    DATA: lv_date           TYPE d,
          lo_ecomcancel_obj TYPE REF TO zcl_ewm_ecomcancellation,
          lt_ecomcanclist   TYPE zotc_ecomcanc_t,
          lt_order_types    TYPE TABLE OF lty_order_types.

    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_DATE'.
          lv_date = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    SELECT  propertyval1 AS ordertype
        FROM z_i_ca_parameter
          WHERE actioncode = @zcl_atg_otc_constants=>gc_otc_e0020_action_code
                             AND propname1 = @zcl_atg_otc_constants=>gc_otc_e0020_auart
                             AND ricefid = @zcl_atg_otc_constants=>gc_otc_e0020
                             AND propertyval2 = 'F'
          INTO TABLE @lt_order_types.

    IF sy-subrc = 0.
*      SELECT * FROM z_i_otc_ecomcancel AS ecomcan
*        FOR ALL ENTRIES IN @lt_order_types
*        WHERE ordertype  = @lt_order_types-ordertype
*        AND cancelsource  = 'B'
*        AND ( cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_new OR cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_err )
*        AND salesorder = '2000002219' AND outbounddeliverynumber = '5000001063'
*        INTO TABLE @DATA(lt_ecomcanc_data).

*     Remove select * and specified required fields here


      SELECT salesorder,
             salesorderlineitem,
        outbounddeliverynumber,
        cancelreference,
        externalcancelid,
        customerreference,
        ordertype,
        orderjourneystatus,
        sourcelocation,
        productdescription,
        orderquantity,
        orderquantityunit,
        waerk,
        cancelstatus,
        errordescription,
        cancelsource,
        cancelsourcename,
        retrycount,
        canceldate,
        cancelreasoncode,
        ispartialcancel,
        isewmdone
        FROM z_i_otc_ecomcancel AS ecomcan
        WHERE cancelsource  = 'B'
        AND ( cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_new
            OR cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_pending
            OR cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_err )
*        AND salesorder = '2000002219' AND outbounddeliverynumber = '5000001063'
        AND ( outbounddeliverynumber = '5000001364' OR outbounddeliverynumber = '5000001369') "  OR outbounddeliverynumber = '5000001302' OR outbounddeliverynumber = '5000001355' )
        INTO TABLE @DATA(lt_ecomcanc_data).

      IF sy-subrc = 0.

        lt_ecomcanclist = CORRESPONDING #( lt_ecomcanc_data ).

        lt_ecomcanclist = CORRESPONDING #( lt_ecomcanc_data MAPPING sales_order = salesorder
                                            line_item = salesorderlineitem
                                            outbound_delivery = outbounddeliverynumber
                                            cancel_reference = cancelreference
                                            external_cancel_id = externalcancelid
                                            customer_reference = customerreference
                                            order_type = ordertype
                                            order_journey_status = orderjourneystatus
                                            source_location = sourcelocation
                                            product_description = productdescription
                                            order_qty = orderquantity
                                            order_qty_unit = orderquantityunit
                                            waerk = waerk
                                            cancel_status = cancelstatus
                                            error_description = errordescription
                                            cancel_source = cancelsource
                                            cancel_source_name = cancelsourcename
                                            retry_count = retrycount
                                            cancel_date = canceldate
                                            cancel_reason_code = cancelreasoncode
                                            is_partial_cancel = ispartialcancel
                                            is_ewm_done = isewmdone ).

        lo_ecomcancel_obj = NEW zcl_ewm_ecomcancellation( ).

        lo_ecomcancel_obj->cancel_orders(
            EXPORTING
                it_canitemlist = lt_ecomcanclist
        ).

      ENDIF.
    ENDIF.


  ENDMETHOD.
ENDCLASS.
