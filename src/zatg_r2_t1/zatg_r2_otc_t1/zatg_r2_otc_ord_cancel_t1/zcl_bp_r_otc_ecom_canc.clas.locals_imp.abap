CLASS lhc_ecomcancellation DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR ecomcancellation
        RESULT result,
      cancelecomorder FOR MODIFY
        IMPORTING keys FOR ACTION ecomcancellation~cancelecomorder,
      setstatus FOR DETERMINE ON SAVE
        IMPORTING keys FOR ecomcancellation~setstatus.
*      setcancelref FOR DETERMINE ON SAVE
*            IMPORTING keys FOR ecomcancellation~setcancelref.
*      setCancelR FOR DETERMINE ON SAVE
*            IMPORTING keys FOR ecomcancellation~setcancelref.
    METHODS: create_background_job
      IMPORTING it_requests      TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request
      RETURNING VALUE(rv_job_id) TYPE string,

      serialize_requests
        IMPORTING it_requests    TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request
        RETURNING VALUE(rv_json) TYPE string,
      get_sysuuid_c36
        RETURNING VALUE(rv_sysuuid_c36) TYPE sysuuid_c36.

ENDCLASS.

CLASS lhc_ecomcancellation IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD cancelecomorder.
    DATA: lt_requests TYPE zcl_otc_ecom_canc_bg_processor=>gtt_cancel_request.
    "DATA: lt_create TYPE TABLE OF z_r_otc_bg_job.

    READ ENTITIES OF z_r_otc_ecomcancellation IN LOCAL MODE
    ENTITY ecomcancellation
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT FINAL(lt_result).


    MODIFY ENTITIES OF z_r_otc_ecomcancellation IN LOCAL MODE
    ENTITY ecomcancellation
    UPDATE
    FIELDS ( cancelstatus )
    WITH VALUE #( FOR ls_key IN keys ( %key = ls_key-%key cancelstatus = zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_pending ) ).

    MODIFY ENTITIES OF z_r_otc_bg_job
    ENTITY z_r_otc_bg_job
    UPDATE
    FIELDS (  cancelsource )
    WITH VALUE #( FOR ls_result IN lt_result ( salesorder = ls_result-salesorder salesorderlineitem = ls_result-salesorderlineitem outbounddelivery = ls_result-outbounddelivery cancelsource = ls_result-cancelsource ) )
    FAILED FINAL(ls_failed).

    LOOP AT ls_failed-z_r_otc_bg_job INTO FINAL(ls_final).
      failed-ecomcancellation = VALUE #( ( %cid = keys[ 1 ]-%cid_ref ) ) .
    ENDLOOP.

  ENDMETHOD.

  METHOD create_background_job.
    TRY.
        DATA(lv_guid) = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        "handle exception
    ENDTRY.

    DATA: lt_value TYPE cl_apj_rt_api=>tt_value_range.

    " Schedule background job using ABAP Application Jobs
    TRY.
        cl_apj_rt_api=>schedule_job( EXPORTING iv_job_template_name   = 'ZTPL_OTC_ECOM_CANCEL_BG'
                                               iv_job_text            = |Ecom Cancellation Background Job { lv_guid }|
                                               is_start_info          = VALUE #( start_immediately = abap_true )
                                               it_job_parameter_value = VALUE #(
                                                 ( name = 'JOB_ID'   t_value = VALUE #( ( low = lv_guid                           sign = 'I' option = 'EQ' ) ) )
                                                 ( name = 'REQUESTS' t_value = VALUE #( ( low = serialize_requests( it_requests ) sign = 'I' option = 'EQ' ) ) )
        )
                                     IMPORTING ev_jobname             = DATA(lv_job_name)
                                              ).
      CATCH cx_apj_rt.
        "handle exception
    ENDTRY.
  ENDMETHOD.

  METHOD serialize_requests.
    " Convert internal table to JSON string for job parameter
    DATA(lo_writer) = cl_sxml_string_writer=>create( ).

    " Use transformation to convert to JSON
    CALL TRANSFORMATION id
      SOURCE data = it_requests
      RESULT XML lo_writer.

    rv_json = cl_abap_conv_codepage=>create_in( )->convert( lo_writer->get_output( ) ).

    " Alternative approach using /UI2/CL_JSON (if available)
    " rv_json = /ui2/cl_json=>serialize( data = it_requests ).
  ENDMETHOD.

  METHOD setstatus.

    TRY.

        MODIFY ENTITIES OF z_r_otc_ecomcancellation IN LOCAL MODE
        ENTITY ecomcancellation
        UPDATE
        FIELDS ( cancelstatus cancelreference  )
        WITH VALUE #( FOR ls_key IN keys ( %key            = ls_key-%key
                                           cancelstatus    = zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_new
                                           cancelreference = get_sysuuid_c36( ) ) )
        FAILED FINAL(ls_failed).


*    TRY.
*        MODIFY ENTITIES OF z_r_otc_ecomcancellation IN LOCAL MODE
*        ENTITY ecomcancellation
*        UPDATE
*        FIELDS ( cancelreference )
*        WITH VALUE #( FOR ls_key IN keys ( ) ( %key = ls_key-%key cancelreference = get_sysuuid_c36( ) ) ).
*        "FAILED FINAL(ls_failed).
*

      CATCH cx_uuid_error.

        "handle exception
    ENDTRY.


  ENDMETHOD.

*  METHOD setCancelRef.
*  TRY.
*        DATA(lv_guid) = cl_system_uuid=>create_uuid_x16_static( ).
*      CATCH cx_uuid_error.
*
*    MODIFY ENTITIES OF z_r_otc_ecomcancellation IN LOCAL MODE
*    ENTITY ecomcancellation
*    UPDATE
*    FIELDS ( CancelReference )
*    WITH VALUE #( FOR ls_key IN keys ( %key = ls_key-%key CancelReference = cl_system_uuid=>create_uuid_x16_static( ) ) )
*    FAILED FINAL(ls_failed).
*
*        "handle exception
*    ENDTRY.
*  ENDMETHOD.


  METHOD get_sysuuid_c36.
    TRY.
        DATA(lv_guid) = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        "handle exception
    ENDTRY.

    TRY.
        CALL METHOD cl_system_uuid=>convert_uuid_x16_static
          EXPORTING
            uuid     = lv_guid
          IMPORTING
            uuid_c36 = rv_sysuuid_c36.
      CATCH cx_uuid_error.
        "handle exception
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
