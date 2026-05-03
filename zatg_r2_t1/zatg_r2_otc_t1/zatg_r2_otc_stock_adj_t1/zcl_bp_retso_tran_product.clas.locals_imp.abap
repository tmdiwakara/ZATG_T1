CLASS lcl_z_r_retso_tran_product DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_retso_tran_product RESULT result.

    METHODS calling_adobe_form FOR MODIFY
      IMPORTING keys FOR ACTION z_r_retso_tran_product~calling_adobe_form.

ENDCLASS.

CLASS lcl_z_r_retso_tran_product IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD calling_adobe_form.
    DATA: lv_status TYPE zd_status.

    DATA: lo_f_trn_prd TYPE REF TO zcl_retso_e0012_adobe_forms.
    CREATE OBJECT lo_f_trn_prd.

    " Retrieve header and item details
    CALL METHOD lo_f_trn_prd->calling_form_trn_prd
      EXPORTING
        iv_ponumber         = keys[ 1 ]-purchasingdocument
      IMPORTING
        ev_printed_in_spool = lv_status.

    IF lv_status IS NOT INITIAL.
      APPEND VALUE #( %tky = keys[ 1 ]-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-information
                               text     = lv_status
                             ) ) TO reported-z_r_retso_tran_product.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_z_r_retso_tran_products DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lcl_z_r_retso_tran_products IMPLEMENTATION.
  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
