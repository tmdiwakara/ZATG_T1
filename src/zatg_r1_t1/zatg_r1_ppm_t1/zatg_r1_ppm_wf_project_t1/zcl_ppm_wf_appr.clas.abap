class ZCL_PPM_WF_APPR definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_SWF_FLEX_IFS_CONDITION_DEF .
  interfaces IF_BLE_BADI_MARKER_INTERFACE .
protected section.
private section.
ENDCLASS.



CLASS ZCL_PPM_WF_APPR IMPLEMENTATION.


  METHOD if_swf_flex_ifs_condition_def~get_conditions.
    DATA(_sap_internal_parameter_values) = VALUE if_ble_badi_runtime=>tt_parameter_value(
      ( parameter_name = 'CT_CONDITION' parameter_value = REF #( ct_condition ) )
      ( parameter_name = 'CT_PARAMETER' parameter_value = REF #( ct_parameter ) )
    ).
    cl_ble_badi_runtime=>if_ble_badi_runtime~open( iv_implementation = 'ZPPM_WF_APPR' it_parameter_values = _sap_internal_parameter_values ).

TRY.
    DATA(lo_wf_step_def) = zcl_ppm_swf_wf_cond_def=>get_instance( ).

    lo_wf_step_def->if_swf_flex_ifs_condition_def~get_conditions(
    CHANGING
    ct_condition = ct_condition
    ct_parameter = ct_parameter ).

      CATCH BEFORE UNWIND cx_no_check cx_static_check cx_dynamic_check INTO DATA(lx_no_handler).
        cl_ble_badi_runtime=>if_ble_badi_runtime~handle_exception( exception = lx_no_handler caller = me ).
    ENDTRY.
    cl_ble_badi_runtime=>if_ble_badi_runtime~close( _sap_internal_parameter_values ).
  ENDMETHOD.
ENDCLASS.
