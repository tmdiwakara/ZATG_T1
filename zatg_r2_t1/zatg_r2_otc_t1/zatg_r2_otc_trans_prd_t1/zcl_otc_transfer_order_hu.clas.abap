CLASS zcl_otc_transfer_order_hu DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider .

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_otc_transfer_order_hu IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

    DATA lv_orderby TYPE string.
    DATA lt_transfer_order_hu TYPE TABLE OF z_i_otc_transfer_orders_hu.

    " Check if the data is requested.
    IF io_request->is_data_requested( ).

      " Pagination
      DATA(lv_top)     = io_request->get_paging( )->get_page_size( ).
      lv_top = COND #( WHEN lv_top < 0 THEN 1 ELSE lv_top ).
      DATA(lv_skip)    = io_request->get_paging( )->get_offset( ).
      DATA(lt_sort)    = io_request->get_sort_elements( ).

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

      "Get filter conditions
      DATA(lv_conditions) =  io_request->get_filter( )->get_as_sql_string( ).

      " Pass the data back in response.
      io_response->set_data( lt_transfer_order_hu ).
      IF io_request->is_total_numb_of_rec_requested(  ).
        io_response->set_total_number_of_records( lines( lt_transfer_order_hu ) ).
      ENDIF.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
