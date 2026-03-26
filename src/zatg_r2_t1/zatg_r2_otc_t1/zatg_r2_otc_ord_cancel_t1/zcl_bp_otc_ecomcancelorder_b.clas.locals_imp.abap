CLASS lhc_boundarycancel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR boundarycancel RESULT result.

    METHODS continueboundarycancel FOR MODIFY
      IMPORTING keys FOR ACTION boundarycancel~continueboundarycancel.

ENDCLASS.

CLASS lhc_boundarycancel IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD continueboundarycancel.
    DATA: lt_invalid         TYPE TABLE FOR READ RESULT z_r_otc_ecomcancelorder_b,
          lt_update_cancel   TYPE TABLE FOR UPDATE z_c_otc_ecomcancel,
          lt_cancel_map      TYPE RESPONSE FOR MAPPED z_c_otc_ecomcancel,
          lt_cancel_fail     TYPE RESPONSE FOR FAILED z_c_otc_ecomcancel,
          lt_cancel_rep      TYPE RESPONSE FOR REPORTED z_c_otc_ecomcancel,
          lt_canitemlist     TYPE zotc_ecomcanc_t,
          lt_canitemlist_out TYPE zotc_ecomcanc_reslt_t.

    " Read the entities for the given keys
    READ ENTITIES OF z_r_otc_ecomcancelorder_b IN LOCAL MODE
      ENTITY boundarycancel
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_selected).

    IF sy-subrc <> 0 OR lt_selected[] IS INITIAL.
      RETURN.
    ENDIF.

    " Process valid keys
    SELECT salesorder, salesorderlineitem, outbounddeliverynumber,
            cancelreference, externalcancelid, customerreference, ordertype,orderjourneystatus,
            sourcelocation, productdescription, orderquantity, orderquantityunit, waerk,
            cancelstatus, errordescription, cancelsource, cancelsourcename, retrycount,
            canceldate, cancelreasoncode, ispartialcancel
        FROM z_c_otc_ecomcancel
        FOR ALL ENTRIES IN @lt_selected
        WHERE salesorder = @lt_selected-salesorder
        AND outbounddeliverynumber = @lt_selected-outbounddeliverynumber
        INTO TABLE @DATA(lt_manualcancelorder).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT lt_manualcancelorder INTO DATA(lv_update).
      APPEND VALUE #( sales_order          = lv_update-salesorder
                      line_item            = lv_update-salesorderlineitem
                      outbound_delivery    = lv_update-outbounddeliverynumber
                      cancel_reference     = lv_update-cancelreference
                      external_cancel_id   = lv_update-externalcancelid
                      customer_reference   = lv_update-customerreference
                      order_type           = lv_update-ordertype
                      order_journey_status = lv_update-orderjourneystatus
                      source_location      = lv_update-sourcelocation
                      product_description  = lv_update-productdescription
                      order_qty            = lv_update-orderquantity
                      order_qty_unit       = lv_update-orderquantityunit
                      waerk                = lv_update-waerk
                      cancel_status        = lv_update-cancelstatus
                      error_description    = lv_update-errordescription
                      cancel_source        = lv_update-cancelsource
                      cancel_source_name   = lv_update-cancelsourcename
                      retry_count          = lv_update-retrycount
                      cancel_date          = lv_update-canceldate
                      cancel_reason_code   = lv_update-cancelreasoncode
                      is_partial_cancel    = lv_update-ispartialcancel
                    ) TO lt_canitemlist.
    ENDLOOP.

    zcl_otc_ecomcancelorder=>call_cancel_order(
      EXPORTING
        it_canitemlist = lt_canitemlist
      IMPORTING
        et_canitemlist = lt_canitemlist_out
    ).

    LOOP AT lt_canitemlist_out ASSIGNING FIELD-SYMBOL(<lf_order>).
      APPEND INITIAL LINE TO lt_update_cancel ASSIGNING FIELD-SYMBOL(<lf_update_cancel>).
      <lf_update_cancel> = CORRESPONDING #( <lf_order> ).
      <lf_update_cancel>-%control-orderjourneystatus = if_abap_behv=>mk-on.
      <lf_update_cancel>-%control-cancelstatus = if_abap_behv=>mk-on.
      <lf_update_cancel>-%control-retrycount = if_abap_behv=>mk-on.
      IF <lf_order>-cancelstatus = 'NEW'.
        <lf_update_cancel>-cancelstatus = 'PENDING'.
        <lf_update_cancel>-%control-cancelstatus = if_abap_behv=>mk-on.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF z_c_otc_ecomcancel
    ENTITY ordercancel
    UPDATE FROM  lt_update_cancel
    MAPPED lt_cancel_map
    FAILED lt_cancel_fail
    REPORTED lt_cancel_rep.

    " Report success message
    APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                  text     = TEXT-000 ) ) TO reported-boundarycancel.

  ENDMETHOD.

ENDCLASS.
