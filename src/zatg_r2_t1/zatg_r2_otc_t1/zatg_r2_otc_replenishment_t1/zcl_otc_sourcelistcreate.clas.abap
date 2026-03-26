CLASS zcl_otc_sourcelistcreate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_otc_sourcelistcreate IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA: lo_sort    TYPE if_rap_query_request=>tt_sort_elements,
          lv_orderby TYPE string,
          lo_paging  TYPE REF TO if_rap_query_paging,
          lv_filter  TYPE REF TO if_rap_query_filter,
          lv_top     TYPE int8,
          lv_skip    TYPE int8.

    lo_paging = io_request->get_paging( ).
    lv_filter = io_request->get_filter( ).
    lo_sort = io_request->get_sort_elements( ).
    lv_top = lo_paging->get_page_size( ).
    lv_skip = lo_paging->get_offset( ).

    DATA(lv_page_size) = lo_paging->get_page_size( ).
    DATA(lv_where) = lv_filter->get_as_sql_string( ).
    DATA(lv_offset) = lo_paging->get_offset( ).

    " Handle Sorting.
    LOOP AT lo_sort INTO DATA(ls_sort).
      lv_orderby = COND #( WHEN ls_sort-descending = abap_true
                           THEN |'{ lv_orderby } { ls_sort-element_name } DESCENDING '|
                           ELSE |'{ lv_orderby } { ls_sort-element_name } ASCENDING '| ).
    ENDLOOP.
    lv_orderby = COND #( WHEN lv_orderby IS INITIAL THEN |'Product ASCENDING'|
                         ELSE                                                          lv_orderby ).

    SELECT * FROM z_i_otc_sourcelistmaterial
        WHERE (lv_where)
        ORDER BY (lv_orderby)
        INTO TABLE @DATA(lt_sourcelist)
        OFFSET @lv_offset
        UP TO @lv_page_size ROWS.

    io_response->set_total_number_of_records( iv_total_number_of_records = lines( lt_sourcelist ) ).
    io_response->set_data( it_data = lt_sourcelist ).


  ENDMETHOD.

ENDCLASS.
