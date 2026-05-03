CLASS zcl_otc_apj_ecom_canc_bg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_apj_rt_exec_object.
    INTERFACES if_apj_dt_exec_object.

  PRIVATE SECTION.
    DATA: mv_job_id   TYPE string,
          mt_requests TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request.

    METHODS: deserialize_requests
      IMPORTING iv_json            TYPE string
      EXPORTING VALUE(et_requests) TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request.
    METHODS get_inputvalue IMPORTING it_params       TYPE if_apj_rt_exec_object=>tt_templ_val
                                     iv_para_name    TYPE string
                           RETURNING VALUE(rv_value) TYPE string
                           .
ENDCLASS.

CLASS zcl_otc_apj_ecom_canc_bg IMPLEMENTATION.
  METHOD if_apj_rt_exec_object~execute.
    " Get job parameters
    mv_job_id = get_inputvalue( it_params = it_parameters iv_para_name = 'JOB_ID' ).
    DATA(lv_requests_json) = get_inputvalue( it_params = it_parameters iv_para_name = 'REQUESTS' ).

    " Deserialize requests
    deserialize_requests( EXPORTING iv_json = lv_requests_json  IMPORTING et_requests = mt_requests ).

    " Execute background cancellation
    zcl_otc_ecom_canc_bg_processor=>execute_bg_cancellation(
      iv_job_id = mv_job_id
      it_requests = mt_requests
    ).
  ENDMETHOD.

  METHOD deserialize_requests.
    " Convert JSON string back to internal table
    DATA(lo_reader) = cl_sxml_string_reader=>create( cl_abap_conv_codepage=>create_out( )->convert( iv_json ) ).

    " Use transformation to convert from JSON
    CALL TRANSFORMATION id
      SOURCE XML lo_reader
      RESULT data = et_requests.

    " Alternative approach using /UI2/CL_JSON (if available)
    " /ui2/cl_json=>deserialize( EXPORTING json = iv_json CHANGING data = rt_requests ).
  ENDMETHOD.

  METHOD get_inputvalue.

    LOOP AT it_params INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'JOB_ID'.
         rv_value   = ls_parameter-low.
        WHEN 'REQUESTS'.
         rv_value = ls_parameter-low.

      ENDCASE.
    ENDLOOP.

  ENDMETHOD.
  METHOD if_apj_dt_exec_object~get_parameters.

  ENDMETHOD.

ENDCLASS.
