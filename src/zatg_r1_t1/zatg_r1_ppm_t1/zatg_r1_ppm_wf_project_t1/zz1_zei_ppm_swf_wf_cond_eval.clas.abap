class ZZ1_ZEI_PPM_SWF_WF_COND_EVAL definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_SWF_FLEX_IFS_CONDITION_EVAL .
  interfaces IF_BLE_BADI_MARKER_INTERFACE .
protected section.
private section.
ENDCLASS.



CLASS ZZ1_ZEI_PPM_SWF_WF_COND_EVAL IMPLEMENTATION.


  method IF_SWF_FLEX_IFS_CONDITION_EVAL~EVALUATE_CONDITION.
       DATA(_sap_internal_parameter_values) = VALUE if_ble_badi_runtime=>tt_parameter_value(
      ( parameter_name = 'IS_SAP_OBJECT_NODE_TYPE' parameter_value = REF #( IS_SAP_OBJECT_NODE_TYPE ) )
      ( parameter_name = 'IS_CONDITION' parameter_value = REF #( IS_CONDITION ) )
      ( parameter_name = 'IT_PARAMETER_VALUE' parameter_value = REF #( IT_PARAMETER_VALUE ) )
      ( parameter_name = 'IV_IS_DRAFT' parameter_value = REF #( IV_IS_DRAFT ) )
      ( parameter_name = 'CV_IS_TRUE' parameter_value = REF #( CV_IS_TRUE ) )
    ).

cl_ble_badi_runtime=>if_ble_badi_runtime~open( iv_implementation = 'ZZ1_ZEI_PPM_SWF_WF_COND_EVAL' it_parameter_values = _sap_internal_parameter_values ).

     TRY.
       data(lo_wf_step_eval) = ZCL_PPM_SWF_WF_COND_DEF=>get_instance( ).

lo_wf_step_eval->if_swf_flex_ifs_condition_eval~evaluate_condition(
exporting
IS_SAP_OBJECT_NODE_TYPE = IS_SAP_OBJECT_NODE_TYPE
IS_CONDITION = IS_CONDITION
IT_PARAMETER_VALUE = IT_PARAMETER_VALUE
IV_IS_DRAFT = IV_IS_DRAFT
changing
CV_IS_TRUE = CV_IS_TRUE ).
        " ------------------------------
        " end of payload
        " ------------------------------
      CATCH BEFORE UNWIND cx_no_check cx_static_check cx_dynamic_check INTO DATA(lx_no_handler).
        cl_ble_badi_runtime=>if_ble_badi_runtime~handle_exception( exception = lx_no_handler caller = me ).
     ENDTRY.
    cl_ble_badi_runtime=>if_ble_badi_runtime~close( _sap_internal_parameter_values ).
  endmethod.
ENDCLASS.
