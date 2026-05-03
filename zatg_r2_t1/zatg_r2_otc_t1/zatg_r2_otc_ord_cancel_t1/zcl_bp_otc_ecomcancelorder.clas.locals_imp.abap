CLASS lhc_ordercancel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ordercancel RESULT result.

    METHODS manualordercancel FOR MODIFY
      IMPORTING keys FOR ACTION ordercancel~manualordercancel.

ENDCLASS.

CLASS lhc_ordercancel IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD manualordercancel.
    DATA: lt_invalid       TYPE TABLE FOR READ RESULT z_r_otc_ecomcancelorder\\ordercancel,
          lt_valid         TYPE TABLE FOR READ RESULT z_r_otc_ecomcancelorder\\ordercancel,
          lt_create_cancel TYPE TABLE FOR CREATE z_c_otc_ecomcancel,
          lt_update_cancel TYPE TABLE FOR UPDATE z_c_otc_ecomcancel,
          lt_cancel_map    TYPE RESPONSE FOR MAPPED z_c_otc_ecomcancel,
          lt_cancel_fail   TYPE RESPONSE FOR FAILED z_c_otc_ecomcancel,
          lt_cancel_rep    TYPE RESPONSE FOR REPORTED z_c_otc_ecomcancel,
          lt_canitemlist   TYPE zotc_ecomcanc_t,
          lt_canitemlist_reslt   TYPE zotc_ecomcanc_reslt_t,
          ls_ecom_return   LIKE LINE OF lt_canitemlist_reslt.

    " Read the entities for the given keys
    READ ENTITIES OF z_r_otc_ecomcancelorder IN LOCAL MODE
      ENTITY ordercancel
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_selected).

    IF lt_selected IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                text = TEXT-006 ) ) TO reported-ordercancel.

      RETURN.
    ENDIF.

    LOOP AT lt_selected INTO DATA(ls_selected).
      IF ( ls_selected-salesordertype = 'R' AND ls_selected-isewmdistributed = abap_false )
            OR  ( ls_selected-salesordertype = 'F' AND ls_selected-orderjourneystatus < 9 AND ls_selected-orderjourneystatus > 0 ).
        APPEND ls_selected TO lt_valid.
      ELSE.
        APPEND ls_selected TO lt_invalid.
      ENDIF.
    ENDLOOP.

    " If invalid entries exist, mark them as FAILED
    IF lt_invalid IS NOT INITIAL.
      LOOP AT lt_invalid ASSIGNING FIELD-SYMBOL(<lf_s_invalid>).
        APPEND VALUE #( %msg = new_message_with_text(   severity = if_abap_behv_message=>severity-error
                                                        text = TEXT-000 ) ) TO reported-ordercancel.

        APPEND VALUE #( %key = <lf_s_invalid>-%key ) TO failed-ordercancel.
      ENDLOOP.
      RETURN.
    ENDIF.

    IF lt_valid IS INITIAL.
      RETURN.
    ENDIF.

    " Process valid keys
    SELECT salesorder, salesorderlineitem, outbounddeliverynumber,
            cancelreference, externalcancelid, customerreference, ordertype,orderjourneystatus,
            sourcelocation, productdescription, orderquantity, orderquantityunit, waerk,
            cancelstatus, errordescription, cancelsource, cancelsourcename, retrycount,
            canceldate, cancelreasoncode, ispartialcancel FROM z_c_otc_ecomcancel
    FOR ALL ENTRIES IN @lt_valid
      WHERE cancelreference = @lt_valid-savedcancelreference
      AND cancelreference IS NOT INITIAL AND cancelreference IS NOT NULL
      INTO TABLE @DATA(lt_resumecancel). "#EC CI_SUBRC

    IF lt_resumecancel IS INITIAL.
      " Process valid keys
      SELECT salesorder, salesorderlineitem, outbounddeliverynumber,
              cancelreference, externalcancelid, customerreference, ordertype,orderjourneystatus,
              sourcelocation, productdescription, orderquantity, orderquantityunit, waerk,
              cancelstatus, errordescription, cancelsource, cancelsourcename, retrycount,
              canceldate, cancelreasoncode, ispartialcancel, salesordertype FROM z_r_otc_ecomcancelorder
      FOR ALL ENTRIES IN @lt_valid
        WHERE salesorder        = @lt_valid-salesorder
          AND outbounddeliverynumber = @lt_valid-outbounddeliverynumber
          AND  ( salesordertype = 'R' OR orderjourneystatus = 8 OR orderjourneystatus = 7 )
        INTO TABLE @DATA(lt_startcancel). "#EC CI_SUBRC

      IF lt_startcancel IS INITIAL.
        " Report success message
        APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                      text = TEXT-008 ) ) TO reported-ordercancel.

        RETURN.
      ENDIF.

      LOOP AT lt_startcancel INTO DATA(lv_create).
        APPEND VALUE #( sales_order = lv_create-salesorder
                        line_item = lv_create-salesorderlineitem
                        outbound_delivery = lv_create-outbounddeliverynumber
                        cancel_reference = lv_create-cancelreference
                        external_cancel_id = lv_create-externalcancelid
                        customer_reference = lv_create-customerreference
                        order_type = lv_create-ordertype
                        order_journey_status = lv_create-orderjourneystatus
                        source_location = lv_create-sourcelocation
                        product_description = lv_create-productdescription
                        order_qty = lv_create-orderquantity
                        order_qty_unit = lv_create-orderquantityunit
                        waerk = lv_create-waerk
                        cancel_status = lv_create-cancelstatus
                        error_description = lv_create-errordescription
                        cancel_source = TEXT-001
                        cancel_source_name = TEXT-002
                        retry_count = lv_create-retrycount
                        cancel_date = lv_create-canceldate
                        cancel_reason_code = lv_create-cancelreasoncode
                        is_partial_cancel = lv_create-ispartialcancel
                        ) TO lt_canitemlist.
      ENDLOOP.
    ELSE.
      LOOP AT lt_resumecancel INTO DATA(lv_update).
        APPEND VALUE #( sales_order = lv_update-salesorder
                        line_item = lv_update-salesorderlineitem
                        outbound_delivery = lv_update-outbounddeliverynumber
                        cancel_reference = lv_update-cancelreference
                        external_cancel_id = lv_update-externalcancelid
                        customer_reference = lv_update-customerreference
                        order_type = lv_update-ordertype
                        order_journey_status = lv_update-orderjourneystatus
                        source_location = lv_update-sourcelocation
                        product_description = lv_update-productdescription
                        order_qty = lv_update-orderquantity
                        order_qty_unit = lv_update-orderquantityunit
                        waerk = lv_update-waerk
                        cancel_status = lv_update-cancelstatus
                        error_description = lv_update-errordescription
                        cancel_source = lv_update-cancelsource
                        cancel_source_name = lv_update-cancelsourcename
                        retry_count = lv_update-retrycount
                        cancel_date = lv_update-canceldate
                        cancel_reason_code = lv_update-cancelreasoncode
                        is_partial_cancel = lv_update-ispartialcancel
                        ) TO lt_canitemlist.
      ENDLOOP.

    ENDIF.

    zcl_otc_ecomcancelorder=>call_cancel_order(
      EXPORTING
        it_canitemlist = lt_canitemlist
      IMPORTING
        et_canitemlist = lt_canitemlist_reslt
    ).

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Start Cancel
    IF lt_startcancel IS NOT INITIAL.
      LOOP AT lt_startcancel ASSIGNING FIELD-SYMBOL(<lf_start>).
        APPEND INITIAL LINE TO lt_create_cancel ASSIGNING FIELD-SYMBOL(<lf_create_cancel>).
        <lf_create_cancel> = CORRESPONDING #( <lf_start> CHANGING CONTROL ).
        <lf_create_cancel>-%cid = sy-tabix.
        <lf_create_cancel>-cancelreference = |{ <lf_start>-salesorder }{ <lf_start>-outbounddeliverynumber }|.
        <lf_create_cancel>-%control-cancelreference = if_abap_behv=>mk-on.
        <lf_create_cancel>-cancelsource = TEXT-001.
        <lf_create_cancel>-%control-cancelsource = if_abap_behv=>mk-on.
        <lf_create_cancel>-cancelsourcename = TEXT-002.
        <lf_create_cancel>-%control-cancelsourcename = if_abap_behv=>mk-on.

        READ TABLE lt_canitemlist_reslt INTO ls_ecom_return WITH KEY salesorder = <lf_start>-salesorder salesorderlineitem = <lf_start>-salesorderlineitem.
        IF ls_ecom_return IS NOT INITIAL.
          <lf_create_cancel>-orderjourneystatus = ls_ecom_return-orderjourneystatus.
          <lf_create_cancel>-%control-orderjourneystatus = if_abap_behv=>mk-on.
          <lf_create_cancel>-cancelstatus = ls_ecom_return-cancelstatus.
          <lf_create_cancel>-%control-cancelstatus = if_abap_behv=>mk-on.
          <lf_create_cancel>-retrycount = ls_ecom_return-retrycount.
          <lf_create_cancel>-%control-retrycount = if_abap_behv=>mk-on.
        ELSE.
          <lf_create_cancel>-cancelstatus = TEXT-003.
          <lf_create_cancel>-%control-cancelstatus = if_abap_behv=>mk-on.
        ENDIF.
      ENDLOOP.

      MODIFY ENTITIES OF z_c_otc_ecomcancel
      ENTITY ordercancel
      CREATE FROM  lt_create_cancel
      MAPPED lt_cancel_map
      FAILED lt_cancel_fail
      REPORTED lt_cancel_rep.

      " Report success message
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                    text = TEXT-005 ) ) TO reported-ordercancel.
    ENDIF.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Resume Cancel
    IF lt_resumecancel IS NOT INITIAL.
      LOOP AT lt_canitemlist_reslt ASSIGNING FIELD-SYMBOL(<lf_resume>).
        APPEND INITIAL LINE TO lt_update_cancel ASSIGNING FIELD-SYMBOL(<lf_update_cancel>).
        <lf_update_cancel> = CORRESPONDING #( <lf_resume> ).
        <lf_update_cancel>-%control-orderjourneystatus = if_abap_behv=>mk-on.
        <lf_update_cancel>-%control-cancelstatus = if_abap_behv=>mk-on.
        <lf_update_cancel>-%control-retrycount = if_abap_behv=>mk-on.
      ENDLOOP.

      MODIFY ENTITIES OF z_c_otc_ecomcancel
      ENTITY ordercancel
      UPDATE FROM  lt_update_cancel
      MAPPED lt_cancel_map
      FAILED lt_cancel_fail
      REPORTED lt_cancel_rep.

      " Report success message
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                    text = TEXT-007 ) ) TO reported-ordercancel.

    ENDIF.
  ENDMETHOD.

ENDCLASS.
