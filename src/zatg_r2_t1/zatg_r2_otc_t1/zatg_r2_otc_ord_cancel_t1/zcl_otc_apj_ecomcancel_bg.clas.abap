CLASS zcl_otc_apj_ecomcancel_bg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_otc_apj_ecomcancel_bg IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    et_parameter_def = VALUE #( ( selname = 'P_DATE'
                                  kind = if_apj_dt_exec_object=>parameter
                                  datatype = 'D'
                                  length = 8
                                  param_text = 'Date'
                                  changeable_ind = abap_true ) ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    TYPES: BEGIN OF lty_order_types,
             ordertype TYPE auart,
           END OF lty_order_types.

    DATA: lv_date           TYPE d,
          lo_ecomcancel_obj TYPE REF TO zcl_otc_ecomcancellation,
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
                             "AND propertyval2 = 'R'
          INTO TABLE @lt_order_types.

    IF sy-subrc = 0.
      SELECT * FROM z_i_otc_ecomcancel AS ecomcan
        FOR ALL ENTRIES IN @lt_order_types
        WHERE ordertype  = @lt_order_types-ordertype
        AND cancelsource  = 'B' AND IsPartialCancel = ''
        AND ( cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_new
            OR cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_pending
            OR cancelstatus = @zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_err )
        AND salesorder = '2000002203' AND outbounddeliverynumber = '5000001043'
        INTO TABLE @DATA(lt_ecomcanc_data). "#EC CI_SUBRC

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

      lo_ecomcancel_obj = NEW zcl_otc_ecomcancellation( ).

      lo_ecomcancel_obj->cancel_orders(
          EXPORTING
              it_canitemlist = lt_ecomcanclist
      ).
    ENDIF.


  ENDMETHOD.

ENDCLASS.
