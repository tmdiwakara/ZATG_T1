CLASS lhc_picking DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR picking RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE picking.

    METHODS read FOR READ
      IMPORTING keys FOR READ picking RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK picking.

    METHODS createhu FOR MODIFY
      IMPORTING keys FOR ACTION picking~createhu RESULT result.
    METHODS confirmqty FOR MODIFY
      IMPORTING keys FOR ACTION picking~confirmqty RESULT result.
    METHODS validatehu FOR MODIFY
      IMPORTING keys FOR ACTION picking~validatehu RESULT result.
    METHODS confirmwt FOR MODIFY
      IMPORTING keys FOR ACTION picking~confirmwt RESULT result.
    METHODS getupc FOR MODIFY
      IMPORTING keys FOR ACTION picking~getupc RESULT result.
    METHODS confirmresource FOR MODIFY
      IMPORTING keys FOR ACTION picking~confirmresource RESULT result.
    METHODS screen1f1details FOR MODIFY
      IMPORTING keys FOR ACTION picking~screen1f1details RESULT result.
    METHODS screen2f4details FOR MODIFY
      IMPORTING keys FOR ACTION picking~screen2f4details RESULT result.
    METHODS screen3f1details FOR MODIFY
      IMPORTING keys FOR ACTION picking~screen3f1details RESULT result.
    METHODS screen3f10print FOR MODIFY
      IMPORTING keys FOR ACTION picking~screen3f10print.
    METHODS screen2f12screen FOR MODIFY
      IMPORTING keys FOR ACTION picking~screen2f12screen RESULT result.
    METHODS productimages FOR MODIFY
      IMPORTING keys FOR ACTION picking~productimages RESULT result.

    TYPES lty_who TYPE n LENGTH 10.
ENDCLASS.

CLASS lhc_picking IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
  ENDMETHOD.

  METHOD read.
  LOOP at keys ASSIGNING FIELD-SYMBOL(<lf_keys>).
    IF <lf_keys>-%key is INITIAL.
        APPEND value #( %tky = <lf_keys>-%tky
        %fail-cause = if_abap_behv=>cause-not_found ) to failed-picking.
    ENDIF.
  endloop.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD createhu.
    DATA ls_hu_details TYPE z_i_ewm_create_hu.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_hu_details = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    lo_picking_helper_inst->create_handling_unit( EXPORTING iv_wh_numb    = ls_keys-warehousenumber
                                                            iv_wh_order   = CONV lty_who( ls_keys-warehouseorder )
                                                            is_hu_details = ls_hu_details
                                                  IMPORTING es_errors     = DATA(ls_errors)
                                                            es_hu_details = DATA(ls_hu_created) ).

    IF ls_errors IS NOT INITIAL.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %msg            = new_message( id       = ls_errors-msgid
                                                     number   = ls_errors-msgno
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_errors-attr1
                                                     v2       = ls_errors-attr2
                                                     v3       = ls_errors-attr3
                                                     v4       = ls_errors-attr4 ) )
             TO reported-picking.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder  ) TO failed-picking.
      RETURN.
    ENDIF.

    APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                    warehouseorder  = ls_keys-warehouseorder ) TO mapped-picking.

    APPEND VALUE #( %cid_ref        = ls_keys-%cid_ref
                    warehousenumber = ls_keys-warehousenumber
                    warehouseorder  = ls_keys-warehouseorder
                    %param          = CORRESPONDING #( ls_hu_created ) ) TO result.
  ENDMETHOD.

  METHOD confirmqty.
    DATA ls_qty_details TYPE z_i_ewm_confirm_qty.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_qty_details = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    lo_picking_helper_inst->confirm_quantity( EXPORTING iv_wh_numb     = ls_keys-warehousenumber
                                                        iv_wh_order    = CONV lty_who( ls_keys-warehouseorder )
                                                        is_qty_details = ls_qty_details
                                              IMPORTING es_error       = DATA(ls_errors) ).

    IF ls_errors IS NOT INITIAL.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %msg            = new_message( id       = ls_errors-msgid
                                                     number   = ls_errors-msgno
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_errors-attr1
                                                     v2       = ls_errors-attr2
                                                     v3       = ls_errors-attr3
                                                     v4       = ls_errors-attr4 ) )
             TO reported-picking.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder  ) TO failed-picking.
      RETURN.

    ELSE.
      APPEND VALUE #( %cid_ref        = ls_keys-%cid_ref
                      warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %param          = CORRESPONDING #( ls_qty_details ) ) TO result.
    ENDIF.
  ENDMETHOD.

  METHOD validatehu.
    DATA ls_hu_details TYPE z_i_ewm_validate_hu.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_hu_details = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    lo_picking_helper_inst->validate_handling_unit( EXPORTING iv_wh_numb    = ls_keys-warehousenumber
                                                              iv_wh_order   = CONV lty_who( ls_keys-warehouseorder )
                                                              is_hu_details = ls_hu_details
                                                    IMPORTING es_error      = DATA(ls_errors) ).

    IF ls_errors IS NOT INITIAL.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %msg            = new_message( id       = ls_errors-msgid
                                                     number   = ls_errors-msgno
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_errors-attr1
                                                     v2       = ls_errors-attr2
                                                     v3       = ls_errors-attr3
                                                     v4       = ls_errors-attr4 ) )
             TO reported-picking.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder  ) TO failed-picking.
      RETURN.

    ELSE.
      APPEND VALUE #( %cid_ref        = ls_keys-%cid_ref
                      warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %param          = CORRESPONDING #( ls_hu_details ) ) TO result.
    ENDIF.
  ENDMETHOD.

  METHOD confirmwt.
    DATA ls_confirm_wt TYPE z_i_ewm_confirm_wt.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_confirm_wt = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    lo_picking_helper_inst->confirm_wo_task( EXPORTING iv_wh_numb    = ls_keys-warehousenumber
                                                       iv_wh_order   = CONV lty_who( ls_keys-warehouseorder )
                                                       is_wo_details = ls_confirm_wt
                                             IMPORTING es_error      = DATA(ls_errors) ).
    IF ls_errors IS NOT INITIAL.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %msg            = new_message( id       = ls_errors-msgid
                                                     number   = ls_errors-msgno
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_errors-attr1
                                                     v2       = ls_errors-attr2
                                                     v3       = ls_errors-attr3
                                                     v4       = ls_errors-attr4 ) )
             TO reported-picking.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder  ) TO failed-picking.
      RETURN.

    ELSE.
      APPEND VALUE #( %cid_ref        = ls_keys-%cid_ref
                      warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %param          = CORRESPONDING #( ls_confirm_wt ) ) TO result.
    ENDIF.
  ENDMETHOD.

  METHOD getupc.
    DATA ls_prod_upc TYPE z_i_ewm_get_upc.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_prod_upc = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    lo_picking_helper_inst->get_product_upc( EXPORTING is_product_upc = ls_prod_upc
                                             IMPORTING es_errors      = DATA(ls_errors)
                                                       es_product_upc = DATA(ls_product_upc) ).
    IF ls_errors IS NOT INITIAL.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %msg            = new_message( id       = ls_errors-msgid
                                                     number   = ls_errors-msgno
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_errors-attr1
                                                     v2       = ls_errors-attr2
                                                     v3       = ls_errors-attr3
                                                     v4       = ls_errors-attr4 ) )
             TO reported-picking.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder  ) TO failed-picking.
      RETURN.

    ELSE.
      APPEND VALUE #( %cid_ref        = ls_keys-%cid_ref
                      warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %param          = CORRESPONDING #( ls_product_upc ) ) TO result.
    ENDIF.
  ENDMETHOD.

  METHOD confirmresource.
    DATA ls_confirm_resource TYPE z_i_ewm_confirm_wt.
    DATA ls_ordim_confirm    TYPE zif_ewm_picking_app_helper=>gty_order_confirm.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_confirm_resource = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    lo_picking_helper_inst->confirm_source_to_resource( EXPORTING iv_wh_numb    = ls_keys-warehousenumber
                                                                  iv_wh_order   = CONV lty_who( ls_keys-warehouseorder )
                                                                  is_wo_details = ls_confirm_resource
                                                                  iv_exc_code   = ls_keys-%param-exceptioncode
                                                        IMPORTING es_error      = DATA(ls_errors)
                                                        CHANGING  ordim_confirm = ls_ordim_confirm ).

    IF ls_errors IS NOT INITIAL.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder
                      %msg            = new_message( id       = ls_errors-msgid
                                                     number   = ls_errors-msgno
                                                     severity = if_abap_behv_message=>severity-error
                                                     v1       = ls_errors-attr1
                                                     v2       = ls_errors-attr2
                                                     v3       = ls_errors-attr3
                                                     v4       = ls_errors-attr4 ) )
             TO reported-picking.
      APPEND VALUE #( warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder  ) TO failed-picking.
      RETURN.

    ELSE.

      APPEND VALUE #( %cid_ref        = ls_keys-%cid_ref
                      warehousenumber = ls_keys-warehousenumber
                      warehouseorder  = ls_keys-warehouseorder ) TO result.
      result[ 1 ]-%param-_wotask = CORRESPONDING #( ls_confirm_resource ).
      IF ls_keys-%param-exceptioncode = 'BIDF'.
        IF ls_ordim_confirm-tanum IS NOT INITIAL.

          result[ 1 ]-%param-_woordimtt = VALUE #( ( CORRESPONDING #( ls_ordim_confirm ) ) ).
          LOOP AT result[ 1 ]-%param-_woordimtt ASSIGNING FIELD-SYMBOL(<lf_ordm>).
            <lf_ordm>-warehousenumber = ls_ordim_confirm-lgnum.
            <lf_ordm>-lgnum = ls_ordim_confirm-lgnum.
            <lf_ordm>-warehouseorder = ls_ordim_confirm-who.
            <lf_ordm>-tanum = ls_ordim_confirm-tanum.
          ENDLOOP.
        ELSEIF ls_ordim_confirm-tanum IS INITIAL AND ls_ordim_confirm-tostat = 'A'.
          result[ 1 ]-%param-status = 'BACK'.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD screen1f1details.
    DATA ls_f1_details TYPE z_i_ewm_screen1_f1_details.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_f1_details = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).

    lo_picking_helper_inst->sc1_f1_get_who_det(
      EXPORTING iv_who         = ls_f1_details-warehouseorder
                is_who         = VALUE #( lgnum = ls_f1_details-warehousenumber
                                          who   = ls_f1_details-warehouseorder )
                it_rf_pick_hus = VALUE #( ( pmat    = ls_f1_details-packmaterial
                                            huident = ls_f1_details-handlingunit ) )
      IMPORTING es_agg_tos     = DATA(ls_ag_tos)
                es_wo_det_out  = DATA(ls_wo_det_out) ).

    ls_keys-%param-_transferorderdata = CORRESPONDING #( ls_ag_tos ).
    ls_keys-%param-_warehousedetails  = CORRESPONDING #( ls_wo_det_out MAPPING warehouseorder = who ).

    APPEND VALUE #( %cid   = ls_keys-%cid
                    %param = CORRESPONDING #( ls_keys-%param )  ) TO result.
  ENDMETHOD.

  METHOD screen2f4details.
    DATA ls_f4_details TYPE z_i_ewm_screen2_f4_wt_list.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_f4_details = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).

    lo_picking_helper_inst->sc2_f4_get_wt_list(
      EXPORTING
        iv_wh_numb       = ls_f4_details-warehousenumber
        iv_wh_order      = ls_f4_details-warehouseorder
        is_wo_details    = CORRESPONDING #( ls_keys-%param-_wodetails )
      IMPORTING
        es_ordim_confirm = DATA(ls_ordim_confirm)
        et_ordim_confirm = DATA(lt_ordim_confirm) ).

    ls_keys-%param-_woordim  = CORRESPONDING #( ls_ordim_confirm ).
    ls_keys-%param-_woordimtt = CORRESPONDING #( lt_ordim_confirm ).

    APPEND VALUE #( %cid   = ls_keys-%cid
                    %param = CORRESPONDING #( ls_keys-%param )  ) TO result.

  ENDMETHOD.

  METHOD screen3f1details.
    DATA ls_f1_details TYPE z_i_ewm_screen3_f1_details.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_f1_details = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).

    lo_picking_helper_inst->sc3_f1_get_who_det( EXPORTING iv_wh_order      = ls_f1_details-warehouseorder
                                                IMPORTING es_ordim_confirm = DATA(ls_ordim_confirm) ).

    ls_keys-%param-_woordim = CORRESPONDING #( ls_ordim_confirm ).

    APPEND VALUE #( %cid   = ls_keys-%cid
                    %param = CORRESPONDING #( ls_keys-%param )  ) TO result.
  ENDMETHOD.

  METHOD screen3f10print.
    DATA ls_f10_print TYPE z_i_ewm_screen3_f10_print.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_f10_print = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).

    lo_picking_helper_inst->f10_print_desthu_det( is_who = VALUE #( lgnum = ls_f10_print-warehousenumber
                                                                    who   = ls_f10_print-warehouseorder ) ).
  ENDMETHOD.

  METHOD screen2f12screen.
    DATA ls_f12_screen TYPE z_i_ewm_screen2_f12_serail.
    DATA ls_sn TYPE zif_ewm_picking_app_helper=>gty_sn.
    DATA lt_sernr TYPE zif_ewm_picking_app_helper=>gty_sernr.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_f12_screen = CORRESPONDING #( ls_keys-%param ).
    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).

    IF ls_keys-%param-_rfsn-serid IS INITIAL.
      lo_picking_helper_inst->sc2_f12_serial_screen(
        EXPORTING
          iv_wh_numb       = ls_f12_screen-warehousenumber
          iv_wh_order      = ls_f12_screen-warehouseorder
        IMPORTING
          es_error         = DATA(ls_error)
        CHANGING
          ct_sernr         = lt_sernr
          cs_sn            =  ls_sn ).
    ELSE.
      lo_picking_helper_inst->sc2_f12_serial_scan(
        CHANGING
          ct_sernr      =  lt_sernr
          cs_sn         =  ls_sn ).
    ENDIF.

    ls_keys-%param-_rfsn    = CORRESPONDING #( ls_sn ).
    ls_keys-%param-_rfsernr = CORRESPONDING #( lt_sernr ).

    APPEND VALUE #( %cid   = ls_keys-%cid
                    %param = CORRESPONDING #( ls_keys-%param )  ) TO result.

  ENDMETHOD.

  METHOD ProductImages.
    DATA ls_images TYPE z_i_ewm_images.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_images = CORRESPONDING #( ls_keys-%param ).

    DATA(lo_picking_helper_inst) = zcl_ewm_picking_app_helper=>get_instance( ).
    DATA(lt_product_url) = lo_picking_helper_inst->sc2_product_images( iv_product   = ls_images-Product
                                                                       iv_wo_number = ls_images-WarehouseOrder ).

    ls_keys-%param-_producturl = CORRESPONDING #( lt_product_url MAPPING ProductURL = image_url ).
    APPEND VALUE #( %cid   = ls_keys-%cid
                    %param = CORRESPONDING #( ls_keys-%param )  ) TO result.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ewm_picking_app DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ewm_picking_app IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.

  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
