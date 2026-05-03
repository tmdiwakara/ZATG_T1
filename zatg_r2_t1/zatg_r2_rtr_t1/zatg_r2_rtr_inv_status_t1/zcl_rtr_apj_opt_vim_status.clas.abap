CLASS zcl_rtr_apj_opt_vim_status DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_rtr_apj_opt_vim_status IMPLEMENTATION.
  METHOD if_apj_rt_exec_object~execute.
    TRY.
        DATA(l_log) = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_RTR_OB_0049'
                                                                                      subobject = 'ZSUBOBJ_I0049'
                                                                                      external_id = 'External ID' ) ).

        DATA(lv_free_text) = cl_bali_free_text_setter=>create( severity =
                                                              if_bali_constants=>c_severity_information
                                                              text = 'Job Started' ).

        l_log->add_item( item = lv_free_text ).

        cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(l_exception).
    ENDTRY.

    DATA(lo_object) = NEW zcl_rtr_opt_vim_status( ).

    lo_object->get_application_job_info(
      RECEIVING
        rt_data_exist = DATA(lv_data_exist)
    ).

    IF lv_data_exist = abap_true.
      TRY.
          l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object      = 'ZAPJ_LOG_RTR_OB_0049'
                                                                                  subobject   = 'ZSUBOBJ_I0049'
                                                                                  external_id = 'External ID' ) ).

          lv_free_text = cl_bali_free_text_setter=>create( severity = if_bali_constants=>c_severity_information
                                                               text = |Open Text VIM Status Sent successfully| ).

          l_log->add_item( item = lv_free_text ).

          cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
          COMMIT WORK.

        CATCH cx_bali_runtime INTO l_exception.
      ENDTRY.
    ELSE.
      TRY.
          l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object      = 'ZAPJ_LOG_RTR_OB_0049'
                                                                                  subobject   = 'ZSUBOBJ_I0049'
                                                                                  external_id = 'External ID' ) ).

          lv_free_text = cl_bali_free_text_setter=>create( severity = if_bali_constants=>c_severity_information
                                                               text = |No Data found for processing| ).

          l_log->add_item( item = lv_free_text ).

          cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
          COMMIT WORK.

        CATCH cx_bali_runtime INTO l_exception.
      ENDTRY.
    ENDIF.
  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters.

  ENDMETHOD.

ENDCLASS.
