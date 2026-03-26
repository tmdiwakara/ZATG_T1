CLASS zcl_mda_hts_imidiate_job DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object ..
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_mda_hts_imidiate_job IMPLEMENTATION.
  METHOD if_apj_rt_exec_object~execute.
    DATA : lv_mode TYPE c VALUE 'C'.
    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_MODE'.
          lv_mode = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    DATA : lo_job TYPE REF TO zcl_mda_hts_create_job.
    lo_job = NEW zcl_mda_hts_create_job(  ).
    if lv_mode eq 'C'.
      lo_job->modify_hts_code(  ).
    else.
        lo_job->modify_hts_code(  ).
        lo_job->hts_code_amenmends(  ).
    endif.
    lo_job->send_email(  ).

  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters.
    et_parameter_def = VALUE #(
  ( selname = 'P_MODE'  kind = if_apj_dt_exec_object=>parameter
    datatype = 'C' length = 1 param_text = 'Create or Ammend'
    changeable_ind = abap_true )
).

    " Return default parameter values, if any
    et_parameter_val = VALUE #(
      ( selname = 'P_MODE' kind = if_apj_dt_exec_object=>parameter
        sign = 'I' option = 'EQ' low = 'C' )
    ).
  ENDMETHOD.

ENDCLASS.
