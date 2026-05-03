CLASS lhc_manualcancel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR manualcancel RESULT result.

    METHODS resumemanualcancel FOR MODIFY
      IMPORTING keys FOR ACTION manualcancel~resumemanualcancel.

ENDCLASS.

CLASS lhc_manualcancel IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD resumemanualcancel.
    DATA: lt_invalid           TYPE TABLE FOR READ RESULT z_r_otc_ecomcancelorder_m\\manualcancel,
          lt_update_cancel     TYPE TABLE FOR UPDATE z_c_otc_ecomcancel,
          lt_cancel_map        TYPE RESPONSE FOR MAPPED z_c_otc_ecomcancel,
          lt_cancel_fail       TYPE RESPONSE FOR FAILED z_c_otc_ecomcancel,
          lt_cancel_rep        TYPE RESPONSE FOR REPORTED z_c_otc_ecomcancel,
          lt_canitemlist       TYPE zcl_otc_ecomcancellation=>gtt_ecomcanclist,
          lt_canitemlist_reslt TYPE zotc_ecomcanc_reslt_t,
          lt_valid             TYPE TABLE FOR READ RESULT z_r_otc_ecomcancelorder_m\\manualcancel.

    " Read the entities for the given keys
    READ ENTITIES OF z_r_otc_ecomcancelorder_m IN LOCAL MODE
      ENTITY manualcancel
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_selected).

    IF lt_selected IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                text = TEXT-001 ) ) TO reported-manualcancel.

      RETURN.
    ENDIF.

    LOOP AT lt_selected INTO DATA(ls_selected).
      IF ls_selected-orderjourneystatus < 9 AND ls_selected-orderjourneystatus > 0.
        APPEND ls_selected TO lt_valid.
      ELSE.
        APPEND ls_selected TO lt_invalid.
      ENDIF.
    ENDLOOP.

    " If invalid entries exist, mark them as FAILED
    IF lt_invalid IS NOT INITIAL.
      LOOP AT lt_invalid ASSIGNING FIELD-SYMBOL(<lf_s_invalid>).
        APPEND VALUE #( %tky = <lf_s_invalid>-%tky
                        %msg = new_message_with_text(   severity = if_abap_behv_message=>severity-error
                                                        text = TEXT-002 ) ) TO reported-manualcancel.

        APPEND VALUE #( %key = <lf_s_invalid>-%key ) TO failed-manualcancel.
      ENDLOOP.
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
      INTO TABLE @DATA(lt_manualcancelorder).             "#EC CI_SUBRC  "#EC CI_FAE_LINES_ENSURED

    LOOP AT lt_manualcancelorder INTO DATA(lv_update).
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
                      "created_by = lv_update-createdby
                      "created_date = lv_update-createddate
                      "last_changed_by = lv_update-lastchangedby
                      "last_changed_at = lv_update-lastchangedat
                      "local_last_changed_at = lv_update-locallastchangedat
                      ) TO lt_canitemlist.
    ENDLOOP.


    zcl_otc_ecomcancelorder=>call_cancel_order(
      EXPORTING
        it_canitemlist = lt_canitemlist
      IMPORTING
        et_canitemlist = lt_canitemlist_reslt
    ).

    LOOP AT lt_canitemlist_reslt ASSIGNING FIELD-SYMBOL(<lf_order>).
      APPEND INITIAL LINE TO lt_update_cancel ASSIGNING FIELD-SYMBOL(<lf_update_cancel>).
      <lf_update_cancel> = CORRESPONDING #( <lf_order> ).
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
                                                  text = TEXT-000 ) ) TO reported-manualcancel.

  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_otc_ecomcancelorder_m DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_otc_ecomcancelorder_m IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
