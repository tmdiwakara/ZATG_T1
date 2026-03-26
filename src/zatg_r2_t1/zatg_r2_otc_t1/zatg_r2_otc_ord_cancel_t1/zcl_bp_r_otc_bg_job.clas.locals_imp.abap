CLASS lhc_z_r_otc_bg_job DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_bg_job RESULT result.

ENDCLASS.

CLASS lhc_z_r_otc_bg_job IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_otc_bg_job DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

    METHODS serialize_requests
      IMPORTING it_requests    TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request
      RETURNING VALUE(rv_json) TYPE string.

ENDCLASS.

CLASS lcl_z_r_otc_bg_job IMPLEMENTATION.

  METHOD save_modified.
    try.
        data(lv_guid) = cl_system_uuid=>create_uuid_x16_static( ).
      catch cx_uuid_error.
        "handle exception
    endtry.

    DATA: lt_value TYPE cl_apj_rt_api=>tt_value_range.
    DATA: lt_requests TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request.

    READ ENTITIES OF z_r_otc_ecomcancellation
    ENTITY ecomcancellation
    ALL FIELDS WITH CORRESPONDING #( update-z_r_otc_bg_job )
    RESULT final(lt_result).

    zcl_ecom_canc_log=>add_log( iv_ref = lt_result[ 1 ]-CancelReference
                                iv_severity = zcl_ecom_canc_log=>gc_severity-error
                                iv_descr = 'Error Occured' ).
    zcl_ecom_canc_log=>add_log( iv_ref = lt_result[ 1 ]-CancelReference
                                iv_severity = zcl_ecom_canc_log=>gc_severity-success
                                iv_descr = 'Success' ).
    zcl_ecom_canc_log=>add_log( iv_ref = lt_result[ 1 ]-CancelReference
                                iv_severity = zcl_ecom_canc_log=>gc_severity-info
                                iv_descr = 'Information' ).

    LOOP AT update-z_r_otc_bg_job INTO DATA(ls_key).

      APPEND VALUE #(
        outbound_delivery = ls_key-OutboundDelivery
        sales_order = ls_key-salesorder
        sales_order_line_item = ls_key-salesorderlineitem
      ) TO lt_requests.
    ENDLOOP.

    " Schedule background job using ABAP Application Jobs
    IF lt_requests IS NOT INITIAL.
      TRY.
          cl_apj_rt_api=>schedule_job(
            EXPORTING
            iv_job_template_name = 'ZTPL_OTC_ECOM_CANC_BG'
            iv_job_text = |Ecom Cancellation Background Job { lv_guid }|
            is_start_info = VALUE #( start_immediately = abap_true )
            it_job_parameter_value = VALUE #(
              ( name = 'JOB_ID' t_value = VALUE #( ( low = lv_guid sign = 'I' option = 'EQ' ) ) )
              ( name = 'REQUESTS' t_value = VALUE #( ( low = serialize_requests( lt_requests )  sign = 'I' option = 'EQ' ) ) )
            )
            IMPORTING
            ev_jobname = data(lv_job_name)
          ).
        CATCH cx_apj_rt.
          reported-z_r_otc_bg_job = VALUE #( ( %key = ls_key-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = Text-000 ) ) ).
          "handle exception
      ENDTRY.
    ENDIF.

  ENDMETHOD.

    METHOD cleanup_finalize.
    ENDMETHOD.

    METHOD serialize_requests.
      " Convert internal table to JSON string for job parameter
      DATA(lo_writer) = cl_sxml_string_writer=>create( ).

      " Use transformation to convert to JSON
      CALL TRANSFORMATION id
        SOURCE data = it_requests
        RESULT XML lo_writer.

      rv_json = cl_abap_conv_codepage=>create_in( )->convert( lo_writer->get_output( ) ).
    ENDMETHOD.

ENDCLASS.
