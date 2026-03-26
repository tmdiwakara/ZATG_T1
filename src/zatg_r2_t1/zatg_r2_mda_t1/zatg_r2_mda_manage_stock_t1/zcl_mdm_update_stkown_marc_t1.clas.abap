class ZCL_MDM_UPDATE_STKOWN_MARC_T1 definition
  public
  final
  create public .

public section.

  interfaces IF_APJ_DT_EXEC_OBJECT .
  interfaces IF_APJ_RT_EXEC_OBJECT .
protected section.
private section.
ENDCLASS.



CLASS ZCL_MDM_UPDATE_STKOWN_MARC_T1 IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    et_parameter_def = VALUE #(
                     ( selname = 'P_PDATE' kind = if_apj_dt_exec_object=>parameter  datatype = 'DATS' length = 8  param_text = 'Creation Date'
                       changeable_ind = abap_true ) ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    DATA lv_date TYPE datum.
    " Getting the actual parameter values
    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_PDATE'. lv_date = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    DATA(lo_obj) = NEW zcl_mdm_update_stkown_marc_t2( ).
    lo_obj->execute_syncprocess( iv_date = lv_date ).
  ENDMETHOD.
ENDCLASS.
