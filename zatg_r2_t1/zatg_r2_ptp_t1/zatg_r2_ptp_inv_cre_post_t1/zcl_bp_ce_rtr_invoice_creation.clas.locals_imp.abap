CLASS lhc_z_ce_rtr_invoice_creation DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF gty_job_request,
        alloc_type   TYPE c LENGTH 1,
        invoice_year TYPE gjahr,
        quarter      TYPE c LENGTH 1,
        period       TYPE c LENGTH 3,
        create_ap    TYPE c LENGTH 1,
      END OF gty_job_request.

    CLASS-DATA gt_job_requests TYPE TABLE OF Gty_job_request.

    CLASS-DATA mo_logs TYPE REF TO if_bali_log.

  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR invoicecreate RESULT result.

    METHODS validateinvoice FOR MODIFY
      IMPORTING keys FOR ACTION invoicecreate~validateinvoice RESULT result.

    METHODS displaylog FOR MODIFY
      IMPORTING keys FOR ACTION invoicecreate~displaylog RESULT result.

    METHODS displaylogs FOR READ
      IMPORTING keys FOR FUNCTION invoicecreate~display_logs RESULT result.

ENDCLASS.

CLASS lhc_z_ce_rtr_invoice_creation IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD validateinvoice.
    DATA(ls_isvalid) = VALUE #( keys[ 1 ]-%param-isvalid OPTIONAL ).

    CLEAR lhc_z_ce_rtr_invoice_creation=>gt_job_requests.

*    IF ls_isvalid = abap_false.
*      " If IsValid is true, skip validation logic
*      RETURN.
*    ENDIF.

    " Create instance of validator
    DATA(lo_validator) = NEW zcl_rtr_invoice_validator( ).

    " Get input parameters from keys
    LOOP AT keys INTO DATA(ls_key).
      " Prepare input structure for Validator
      DATA(ls_input) = VALUE zcl_rtr_invoice_validator=>ty_input(
        quarter      = ls_key-%param-quarter
        period       = ls_key-%param-period
        invoiceyear  = ls_key-%param-invoiceyear
        alloc_type   = ls_key-%param-alloctype
      ).

      " Call appropriate validation method based on allocation type
      DATA(ls_result) = COND zcl_rtr_invoice_validator=>ty_result(

        "ATG Header Validation
        WHEN ls_input-alloc_type = 'H'
        THEN lo_validator->validate_alloc_type_h( ls_input )

        "ATG Retail Validation
        WHEN ls_input-alloc_type = 'R'
        THEN lo_validator->validate_alloc_type_r( ls_input )

        "If others then error
        ELSE VALUE #( is_valid = abap_false
                      message = TEXT-000
                      message_type = 'E' )
      ).

      " Add message to result based on validation outcome
      DATA(lv_severity) = COND if_abap_behv_message=>t_severity(
        WHEN ls_result-message_type = 'E' THEN if_abap_behv_message=>severity-error
        WHEN ls_result-message_type = 'S' THEN if_abap_behv_message=>severity-success
        WHEN ls_result-message_type = 'I' THEN if_abap_behv_message=>severity-information
        ELSE if_abap_behv_message=>severity-error
      ).

      IF ls_result-message_type = 'E'.
        APPEND VALUE #( %cid = ls_key-%cid
                         ) TO failed-invoicecreate.

        result = VALUE #( ( %cid = ls_key-%cid %param = VALUE #( isvalid = abap_false reason = TEXT-001 ) ) ).
      ENDIF.

      APPEND VALUE #( %cid = ls_key-%cid
                     %msg = new_message( id = 'ZCL_INVOICE_MSG'
                                       number = COND #( WHEN ls_result-message_type = 'E' THEN '001'
                                                        WHEN ls_result-message_type = 'S' THEN '002'
                                                        ELSE '003' )
                                       severity = lv_severity
                                       v1 = ls_result-message )
                                       ) TO reported-invoicecreate.

    ENDLOOP.

    IF ls_key-%param-isvalid = abap_true AND ls_result-is_valid = abap_true.

      " Store job parameters for later execution in save_modified
      DATA(lv_alloc_type) = ls_input-alloc_type.

      " Store job request in global table
      APPEND VALUE #(
        alloc_type   = lv_alloc_type
        invoice_year = ls_input-invoiceyear
        quarter      = ls_input-quarter
        period       = ls_input-period
        create_ap    = abap_true        " Create both AR and AP
      ) TO gt_job_requests.

      " Validation success message
      DATA lv_msg TYPE string.

      IF lv_alloc_type = 'H'.
        lv_msg = TEXT-002.

      ELSEIF lv_alloc_type = 'R'.
        lv_msg = TEXT-003.

      ELSE.
        lv_msg = TEXT-004.
      ENDIF.

      APPEND VALUE #( %cid = ls_key-%cid
                      %msg = new_message_with_text(
                                          severity = if_abap_behv_message=>severity-success
                                          text = lv_msg )
                                        ) TO reported-invoicecreate.

      " Schedule application jobs for all pending invoice requests
      LOOP AT gt_job_requests INTO DATA(ls_job_request).

        DATA(ls_job_params) = VALUE zcl_rtr_apj_invc_posting=>gty_job_params(
                              alloc_type   = ls_job_request-alloc_type
                              invoice_year = ls_job_request-invoice_year
                              quarter      = ls_job_request-quarter
                              period       = ls_job_request-period
                              create_ap    = ls_job_request-create_ap ).

        IF NOT ls_job_params IS INITIAL.
          DATA(lo_processor) = NEW zcl_rtr_apj_invc_posting( ).
          lo_processor->execute( EXPORTING is_params = ls_job_params
                                 IMPORTING eo_log = mo_logs ).
        ENDIF.
        CLEAR: ls_job_request, ls_job_params.
      ENDLOOP.

    ENDIF.

  ENDMETHOD.

  METHOD displaylog.

    DATA(lo_obj) = NEW zcl_rtr_invoice_logs(  ).

    DATA(ls_job_request) = VALUE #( lhc_z_ce_rtr_invoice_creation=>gt_job_requests[ 1 ] ).


    lo_obj->fetch_slg_logs( EXPORTING is_input = CORRESPONDING #( ls_job_request )
                            IMPORTING et_logs  = DATA(lt_logs) ).

    LOOP AT lt_logs INTO DATA(ls_logs).

      APPEND VALUE #(   %param = VALUE #( messagetype   = ls_logs-msgty
                                          loghandle     = ls_logs-lognumber
                                          messagenumber = ls_logs-msgnumber
                                          messageid     = ls_logs-msgid
                                          msgno         = ls_logs-msgno
                                          messagevar1   = ls_logs-msgv1
                                          messagevar2   = ls_logs-msgv2
                                          messagevar3   = ls_logs-msgv3
                                          messagevar4   = ls_logs-msgv4
                                          msgout        = ls_logs-msgout
                                          logdate       = ls_logs-aldate
                                          logtime       = ls_logs-altime
                                          loguser       = ls_logs-aluser ) ) TO result.
      CLEAR: ls_logs.
    ENDLOOP.

  ENDMETHOD.

  METHOD displaylogs.
    DATA: ls_job_request TYPE lhc_z_ce_rtr_invoice_creation=>Gty_job_request,
          lt_logs        TYPE zptpslglogs_t.

    DATA(lv_key) = keys[ 1 ].
    " Instantiate the log handler object
    DATA(lo_log_handler) = NEW zcl_rtr_invoice_logs( ).

    " Safely retrieve the first job request if available

    IF lhc_z_ce_rtr_invoice_creation=>gt_job_requests IS NOT INITIAL.
      ls_job_request = lhc_z_ce_rtr_invoice_creation=>gt_job_requests[ 1 ].

      " Fetch application logs
      lo_log_handler->fetch_slg_logs(
        EXPORTING
          is_input = CORRESPONDING #( ls_job_request )
        IMPORTING
          et_logs  = lt_logs
      ).

      " Process and append logs to result
      LOOP AT lt_logs INTO DATA(ls_log).
        APPEND VALUE #(
        %cid = lv_key-%cid
          %param = VALUE #(
            messagetype   = ls_log-msgty
            loghandle     = ls_log-lognumber
            messagenumber = ls_log-msgnumber
            messageid     = ls_log-msgid
            msgno         = ls_log-msgno
            messagevar1   = ls_log-msgv1
            messagevar2   = ls_log-msgv2
            messagevar3   = ls_log-msgv3
            messagevar4   = ls_log-msgv4
            msgout        = ls_log-msgout
            logdate       = ls_log-aldate
            logtime       = ls_log-altime
            loguser       = ls_log-aluser
          )
        ) TO result.
      ENDLOOP.
    ELSE.
      DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
      DATA(lv_time) = cl_abap_context_info=>get_system_time(  ).

      " Fetch slg1 logs
      lo_log_handler->fetch_slg_logs_fg(
*        EXPORTING
*          is_input = CONV #( ls_job_request )
        IMPORTING
          et_logs  = lt_logs
      ).
      " Process and append logs to result
      LOOP AT lt_logs INTO ls_log.
        IF ls_log-msgv1 CP '*Document:*'.
          APPEND VALUE #(
    %cid = lv_key-%cid
      %param = VALUE #(
        messagetype   = ls_log-msgty
        loghandle     = ls_log-lognumber
        messagenumber = ls_log-msgnumber
        messageid     = ls_log-msgid
        msgno         = ls_log-msgno
*        messagetext   = "'Invoice Posting'
        messagevar1   = ls_log-msgv1
*            messagevar2   = ls_log-msgv2
*            messagevar3   = ls_log-msgv3
*            messagevar4   = ls_log-msgv4
        msgout        = ls_log-msgout
        logdate       = cl_abap_context_info=>get_system_date( ) "ls_log-aldate
        logtime       = ls_log-altime
        loguser       = ls_log-aluser
      )
    ) TO result.
        ELSE.
          APPEND VALUE #(
  %cid = lv_key-%cid
    %param = VALUE #(
      messagetype   = ls_log-msgty
      loghandle     = ls_log-lognumber
      messagenumber = ls_log-msgnumber
      messageid     = ls_log-msgid
      msgno         = ls_log-msgno
      messagetext   = | { ls_log-msgv1 } { ls_log-msgv2 } { ls_log-msgv3 } { ls_log-msgv4 } |
*            messagevar1   = ls_log-msgv1
*            messagevar2   = ls_log-msgv2
*            messagevar3   = ls_log-msgv3
*            messagevar4   = ls_log-msgv4
      msgout        = ls_log-msgout
      logdate       = ls_log-aldate
      logtime       = ls_log-altime
      loguser       = ls_log-aluser
    )
  ) TO result.
        ENDIF.

      ENDLOOP.
*      APPEND VALUE #( %cid = lv_key-%cid
*                      %param = VALUE #(
*                                    messagetype   = 'E'
*                                    loghandle     = '001'
*                                    messagenumber = ''
*                                    messageid     = ''
*                                    msgno         = ''
*                                    messagevar1   = ''
*                                    messagevar2   = ''
*                                    messagevar3   = ''
*                                    messagevar4   = ''
*                                    msgout        = ''
*                                    logdate       = lv_date
*                                    logtime       = lv_time
*                                    loguser       = sy-uname
*       )
*       ) TO result.

    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_ce_rtr_invoice_creation DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_ce_rtr_invoice_creation IMPLEMENTATION.

  METHOD save_modified.

    " Schedule application jobs for all pending invoice requests
*    LOOP AT lhc_z_ce_rtr_invoice_creation=>gt_job_requests INTO DATA(ls_job_request).
*
*      DATA(ls_job_params) = VALUE zcl_rtr_apj_invc_posting=>ty_job_params(
*                             alloc_type   = ls_job_request-alloc_type
*                             invoice_year = ls_job_request-invoice_year
*                             quarter      = ls_job_request-quarter
*                             period       = ls_job_request-period
*                             create_ap    = ls_job_request-create_ap ).
*
*      IF NOT ls_job_params IS INITIAL.
*        DATA(lo_processor) = NEW zcl_rtr_apj_invc_posting( ).
*        lo_processor->execute( ls_job_params ).
*      ENDIF.
*      CLEAR: ls_job_request, ls_job_params.
*    ENDLOOP.

    DATA(lo_obj) = NEW zcl_rtr_invoice_logs(  ).
    lo_obj->save_logs( EXPORTING ir_log = lhc_z_ce_rtr_invoice_creation=>mo_logs ).

    " Clear the global table after processing
*    CLEAR lhc_z_ce_rtr_invoice_creation=>gt_job_requests.

  ENDMETHOD.

  METHOD cleanup_finalize.

    " Clear job requests in case of Roll Back
    CLEAR lhc_z_ce_rtr_invoice_creation=>gt_job_requests.

  ENDMETHOD.

ENDCLASS.
