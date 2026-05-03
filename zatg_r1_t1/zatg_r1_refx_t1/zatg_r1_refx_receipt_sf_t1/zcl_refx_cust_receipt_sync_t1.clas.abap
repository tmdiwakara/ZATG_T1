CLASS zcl_refx_cust_receipt_sync_t1 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_refx_cust_receipt_sync_t1 IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.

    " Return the supported parameters here
    et_parameter_def = VALUE #(
      ( selname = 'P_PDATE' kind = if_apj_dt_exec_object=>parameter     datatype = 'DATS' length = 8  param_text = 'Posting Date'  changeable_ind = abap_true )
    ).

  ENDMETHOD.

  METHOD if_apj_rt_exec_object~execute.
    DATA lv_date TYPE datum.
    " Getting the actual parameter values
    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_PDATE'. lv_date = ls_parameter-low.
      ENDCASE.
    ENDLOOP.
    zcl_refx_cust_receipt_sync_t2=>execute_syncprocess( EXPORTING iv_pdate = lv_date ).
  ENDMETHOD.
ENDCLASS.
