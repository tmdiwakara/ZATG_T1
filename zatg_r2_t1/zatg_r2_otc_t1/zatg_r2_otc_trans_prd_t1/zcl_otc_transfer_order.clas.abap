CLASS zcl_otc_transfer_order DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_rap_query_provider .

  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_otc_transfer_order IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA lv_orderby        TYPE string.
    DATA lt_transfer_order TYPE TABLE OF z_r_otc_transfer_orders.

    " Check if the data is requested.
    IF NOT io_request->is_data_requested( ).
      RETURN.
    ENDIF.

    " Pagination
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA(lv_top) = io_request->get_paging( )->get_page_size( ).
    lv_top = COND #( WHEN lv_top < 0 THEN 1 ELSE lv_top ).
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA(lv_skip) = io_request->get_paging( )->get_offset( ).
    DATA(lt_sort) = io_request->get_sort_elements( ).

    " Handle Sorting.
    LOOP AT lt_sort INTO DATA(ls_sort).
      IF ls_sort-descending = abap_true.
        lv_orderby = |'{ lv_orderby } { ls_sort-element_name } DESCENDING '|.
      ELSE.
        lv_orderby = |'{ lv_orderby } { ls_sort-element_name } ASCENDING '|.
      ENDIF.
    ENDLOOP.
    IF lv_orderby IS INITIAL.
      lv_orderby = 'STOREID'.
    ENDIF.

    " Get filter conditions
    TRY.
        " Store ID
        DATA(lt_sel_opt) = io_request->get_filter( )->get_as_ranges( ).
        DATA(lr_store_id) = VALUE #( lt_sel_opt[ name = 'STOREID' ]-range OPTIONAL ).

        " Product ID
        lt_sel_opt = io_request->get_filter( )->get_as_ranges( ).
        DATA(lr_prod_id) = VALUE #( lt_sel_opt[ name = 'PRODUCTTRANSFERID' ]-range OPTIONAL ).

        " Order ID
        lt_sel_opt = io_request->get_filter( )->get_as_ranges( ).
        DATA(lr_order_id) = VALUE #( lt_sel_opt[ name = 'ORDERID' ]-range OPTIONAL ).

      CATCH cx_rap_query_filter_no_range.

    ENDTRY.

    SELECT * FROM z_i_otc_rtst_tp_transfer
      WHERE StoreId           IN @lr_store_id
        AND ProductTransferId IN @lr_prod_id
        AND OrderId           IN @lr_order_id
      INTO TABLE @DATA(lt_tp_transfer).
    IF sy-subrc IS INITIAL.
      lt_transfer_order = VALUE #( FOR ls_transfer IN lt_tp_transfer (
                                   StoreID           = ls_transfer-StoreId
                                   ProductTransferId = ls_transfer-ProductTransferId
                                   StorageLocationid = ls_transfer-StorageLocation
                                   receivingSiteId   = ls_transfer-receivingSiteId
                                   ReasonCode        = ls_transfer-ReasonCode
                                   Note              = ls_transfer-Note
                                   DueAt             = ls_transfer-DueAt
                                   OrderId           = ls_transfer-OrderId
                                   DeliveryId        = ls_transfer-DeliveryId
                                   ProcessingState   = ls_transfer-ProcessingState
                                   SubmittingState   = ls_transfer-SubmittingState
                                   ChangedAt         = ls_transfer-ChangedAt
                                   FollowOnActivity  = ls_transfer-FuCode ) ).
    ENDIF.

    " Pass the data back in response.
    io_response->set_data( lt_transfer_order ).
    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_transfer_order ) ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
