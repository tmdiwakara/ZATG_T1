CLASS zcl_ewm_picking_app_get DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA gt_wo_details TYPE TABLE OF z_i_ewm_picking_app.
    DATA gt_wo_details_ori type table of ZEWM_PICKING_APP_S.
ENDCLASS.



CLASS ZCL_EWM_PICKING_APP_GET IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    DATA lv_wo_numb    TYPE zwo_numb.
    DATA lv_queue_name TYPE /scwm/de_queue.
    DATA lv_guided     TYPE c LENGTH 1.
    DATA lv_orderby    TYPE string.

    IF NOT io_request->is_data_requested( ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lt_filters) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
    ENDTRY.

    LOOP AT lt_filters INTO DATA(ls_filter).

      " Warehouse number
      lv_wo_numb = COND #( WHEN ls_filter-name = 'WAREHOUSEORDER'
                           THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                           ELSE lv_wo_numb ).

      " Queue Name
      lv_queue_name = COND #( WHEN ls_filter-name = 'QUEUENAME'
                              THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                              ELSE lv_queue_name ).

      " Queue Name
      lv_guided = COND #( WHEN ls_filter-name = 'PICKINGQUIDED'
                          THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                          ELSE lv_guided ).
    ENDLOOP.

    " Handle Pagination
    DATA(lv_top)  = io_request->get_paging( )->get_page_size( ).
    DATA(lv_skip) = io_request->get_paging( )->get_offset( ).
    DATA(lt_sort) = io_request->get_sort_elements( ).
    lv_top        = COND #( WHEN lv_top < 0 THEN 1 ELSE lv_top ).

    " Handle Sorting.
    LOOP AT lt_sort INTO DATA(ls_sort).
      lv_orderby = COND #( WHEN ls_sort-descending = abap_true
                           THEN |'{ lv_orderby } { ls_sort-element_name } DESCENDING '|
                           ELSE |'{ lv_orderby } { ls_sort-element_name } ASCENDING '| ).
    ENDLOOP.
    lv_orderby = COND #( WHEN lv_orderby IS INITIAL
                         THEN |'WAREHOUSEORDER ASCENDING'|
                         ELSE lv_orderby ).

    " Work order number will not be populated for Action. Bypass get logic in this case.
    IF lv_wo_numb IS INITIAL AND lv_queue_name IS INITIAL AND lv_guided IS INITIAL.
      io_response->set_data( gt_wo_details ).
      RETURN.
    ENDIF.

    zcl_ewm_picking_app_select=>execute_select(
        EXPORTING iv_queue_name = lv_queue_name
        iv_guided = lv_guided
        iv_wo_numb = lv_wo_numb
        IMPORTING
        es_error = data(ls_error)
        et_wo_details = gt_wo_details_ori
     ).

     MOVE-CORRESPONDING gt_wo_details_ori to gt_wo_details.


*    " Get the Work Order Details
*    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
*    lo_picking_helper_inst->delete_shma_instance( ).
*    IF lv_queue_name IS NOT INITIAL.
*      lo_picking_helper_inst->get_workorder_detialy_by_queue( EXPORTING iv_queuename     = lv_queue_name
*                                                              IMPORTING es_ordim_confirm = DATA(ls_ordim_confirm)
*                                                                        es_who           = DATA(ls_who)
*                                                                        et_rf_pick_hus   = DATA(lt_rf_pick_hus)
*                                                                        et_ordim_confirm = DATA(lt_ordim_confirm)
*                                                                        es_wme_verif     = DATA(ls_wme_verif)
*                                                                        es_error         = DATA(ls_error)  ).
*    ELSEIF lv_guided IS NOT INITIAL.
*      lo_picking_helper_inst->get_workorder_detialy_guided( IMPORTING es_ordim_confirm = ls_ordim_confirm
*                                                                      es_who           = ls_who
*                                                                      et_rf_pick_hus   = lt_rf_pick_hus
*                                                                      et_ordim_confirm = lt_ordim_confirm
*                                                                      es_wme_verif     = ls_wme_verif
*                                                                      es_error         = ls_error  ).
*    ELSE.
*      lo_picking_helper_inst->get_workorder_details( EXPORTING iv_workorder     = lv_wo_numb
*                                                     IMPORTING es_ordim_confirm = ls_ordim_confirm
*                                                               es_who           = ls_who
*                                                               et_rf_pick_hus   = lt_rf_pick_hus
*                                                               et_ordim_confirm = lt_ordim_confirm
*                                                               es_wme_verif     = ls_wme_verif
*                                                               es_error         = ls_error  ).
*    ENDIF.

    " Error Handling
    IF ls_error IS NOT INITIAL.
      io_response->set_data( gt_wo_details ).
      RAISE EXCEPTION NEW lcl_exception_pick_app( textid = ls_error ).
      RETURN.
    ENDIF.

*    IF lt_ordim_confirm IS NOT INITIAL.
*
*
*      SELECT * FROM z_i_ewm_rf_product_details
*        FOR ALL ENTRIES IN @lt_ordim_confirm
*        WHERE whnumber    = @lt_ordim_confirm-lgnum
*          AND whorder     = @lt_ordim_confirm-who
*          AND productuuid = @lt_ordim_confirm-matid
*        INTO TABLE @DATA(lt_product_details).
*
*      LOOP AT lt_ordim_confirm INTO DATA(ls_ord_confirm).
*        DATA(ls_product_detail) = VALUE #( lt_product_details[ whnumber = ls_ord_confirm-lgnum
*                                                               whorder  = ls_ord_confirm-who
*                                                               whtask   = ls_ord_confirm-tanum ] OPTIONAL ).
*        IF ls_product_detail-status <> ''.
*          CONTINUE.
*        ENDIF.
*
*
*
*        APPEND VALUE #( warehousenumber           = ls_who-lgnum
*                        warehouseorder            = ls_who-who
*                        activityarea              = ls_who-areawho
*                        plannedhu                 = ls_ord_confirm-sumphu
*                        pickhu                    = ls_ord_confirm-pickhu
*                        tasknumberr               = ls_ord_confirm-tanum
*                        sourcehu                  = ls_product_detail-sourcehu
*                        destinationhu             = ls_product_detail-destinationhu
*                        storagebin                = ls_ord_confirm-vlpla
*                        destinationbin            = ls_ord_confirm-nlpla
*                        destinationstoragesection = ls_ord_confirm-nlber
*                        destinationstoragetype    = ls_ord_confirm-nltyp
*                        product                   = ls_product_detail-product
*                        productname               = ls_product_detail-productname
*                        productuuid               = ls_ord_confirm-matid
*                        quantity                  = ls_ord_confirm-vsolm
*                        uom                       = ls_ord_confirm-meins
*                        storagetype               = ls_ord_confirm-vltyp
*                        warehouseorderstatus      = ls_ord_confirm-tostat
*                        packmaterial              = value #( lt_rf_pick_hus[ sy-tabix ]-pmat OPTIONAL )
*                        upc                       = ls_product_detail-upc
*                        warehouseorderuuid        = ls_ord_confirm-huid ) TO gt_wo_details.
*      ENDLOOP.
*
*    ENDIF.
    " copy the response pay load back.
    io_response->set_data( gt_wo_details ).
  ENDMETHOD.
ENDCLASS.
