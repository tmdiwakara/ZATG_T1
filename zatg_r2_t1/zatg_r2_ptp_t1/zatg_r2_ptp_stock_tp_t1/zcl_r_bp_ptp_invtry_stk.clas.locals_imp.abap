CLASS lhc_z_r_ptp_invtry_stk DEFINITION INHERITING FROM cl_abap_behavior_handler.

    DATA: ls_soap_request  TYPE zptp_inv_stk_out,
          ls_soap_response TYPE zptp_inv_stk_in.

  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR z_r_ptp_invtry_stk_details RESULT result.

    METHODS getstockdata FOR MODIFY
      IMPORTING keys FOR ACTION z_r_ptp_invtry_stk_details~getstockdata RESULT result.

ENDCLASS.

CLASS lhc_z_r_ptp_invtry_stk IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD getstockdata.

    DATA: lt_input TYPE TABLE OF zptpinventorystk_s.

    DATA(lo_stock) = NEW zcl_ptp_inv_stock_details(  ).

    lt_input = CORRESPONDING #( keys[ 1 ]-%param-stockdata MAPPING material = material
                                                                   plant    = plant
                                                                   vendor   = vendor ).
    lo_stock->get_stock_data( EXPORTING it_input = lt_input
                              IMPORTING ev_message = DATA(lv_msg)
                                        es_soap_request = DATA(ls_soap_request)
                                        es_soap_response = DATA(ls_soap_response) ).

    IF keys[ 1 ]-%param-sendstock = abap_true.
      result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( message = lv_msg ) ) ) .
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ptp_invtry_stk DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ptp_invtry_stk IMPLEMENTATION.

  METHOD save_modified.

    CHECK sy-subrc IS INITIAL.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
