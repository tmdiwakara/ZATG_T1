CLASS lcl_z_r_otc_ecomcancel DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_otc_ecomcancel IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_canitemlist TYPE zcl_otc_ecomcancellation=>gtt_ecomcanclist.

    IF create-ordercancel IS NOT INITIAL.
      LOOP AT create-ordercancel INTO DATA(ls_create).
        APPEND VALUE #( sales_order = ls_create-salesorder
                        line_item = ls_create-salesorderlineitem
                        outbound_delivery = ls_create-outbounddeliverynumber
                        cancel_reference = ls_create-cancelreference
                        external_cancel_id = ls_create-externalcancelid
                        customer_reference = ls_create-customerreference
                        order_type = ls_create-ordertype
                        order_journey_status = ls_create-orderjourneystatus
                        source_location = ls_create-sourcelocation
                        product_description = ls_create-productdescription
                        order_qty = ls_create-orderquantity
                        order_qty_unit = ls_create-orderquantityunit
                        waerk = ls_create-waerk
                        cancel_status = ls_create-cancelstatus
                        error_description = ls_create-errordescription
                        cancel_source = ls_create-cancelsource
                        cancel_source_name = ls_create-cancelsourcename
                        retry_count = ls_create-retrycount
                        cancel_date = ls_create-canceldate
                        cancel_reason_code = ls_create-cancelreasoncode
                        is_partial_cancel = ls_create-ispartialcancel
                        created_by = ls_create-createdby
                        created_date = ls_create-createddate
                        last_changed_by = ls_create-lastchangedby
                        last_changed_at = ls_create-lastchangedat
                        local_last_changed_at = ls_create-locallastchangedat ) TO lt_canitemlist.
      ENDLOOP.
    ENDIF.

    IF update-ordercancel IS NOT INITIAL.
      LOOP AT update-ordercancel INTO DATA(ls_update).
        APPEND VALUE #( sales_order = ls_update-salesorder
                        line_item = ls_update-salesorderlineitem
                        outbound_delivery = ls_update-outbounddeliverynumber
                        cancel_reference = ls_update-cancelreference
                        external_cancel_id = ls_update-externalcancelid
                        customer_reference = ls_update-customerreference
                        order_type = ls_update-ordertype
                        order_journey_status = ls_update-orderjourneystatus
                        source_location = ls_update-sourcelocation
                        product_description = ls_update-productdescription
                        order_qty = ls_update-orderquantity
                        order_qty_unit = ls_update-orderquantityunit
                        waerk = ls_update-waerk
                        cancel_status = ls_update-cancelstatus
                        error_description = ls_update-errordescription
                        cancel_source = ls_update-cancelsource
                        cancel_source_name = ls_update-cancelsourcename
                        retry_count = ls_update-retrycount
                        cancel_date = ls_update-canceldate
                        cancel_reason_code = ls_update-cancelreasoncode
                        is_partial_cancel = ls_update-ispartialcancel
                        created_by = ls_update-createdby
                        created_date = ls_update-createddate
                        last_changed_by = ls_update-lastchangedby
                        last_changed_at = ls_update-lastchangedat
                        local_last_changed_at = ls_update-locallastchangedat ) TO lt_canitemlist.
      ENDLOOP.
    ENDIF.

    "zcl_otc_ecomcancelorder=>call_cancel_order( it_canitemlist = lt_canitemlist ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_ordercancel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ordercancel RESULT result.

ENDCLASS.

CLASS lhc_ordercancel IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
