CLASS lcl_z_r_retso_tran_stock DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_retso_tran_stock RESULT result.

    METHODS calling_adobe_form_ts FOR MODIFY
      IMPORTING keys FOR ACTION z_r_retso_tran_stock~calling_adobe_form_ts.

ENDCLASS.

CLASS lcl_z_r_retso_tran_stock IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD calling_adobe_form_ts.
    DATA: lv_matdoc TYPE mblnr.
    DATA: lv_status TYPE zd_status.

    lv_matdoc = keys[ 1 ]-materialdocument.


    "calling adobe form
    zcl_otc_stk_posting_form=>call_adobe_form(
      IMPORTING
        ev_doc_number =  lv_matdoc
     RECEIVING
      rv_status = lv_status ).

    IF lv_status IS NOT INITIAL.
      APPEND VALUE #( %tky = keys[ 1 ]-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-information
                               text     = lv_status
                             ) ) TO reported-z_r_retso_tran_stock.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_retso_tran_stocks DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_retso_tran_stocks IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
