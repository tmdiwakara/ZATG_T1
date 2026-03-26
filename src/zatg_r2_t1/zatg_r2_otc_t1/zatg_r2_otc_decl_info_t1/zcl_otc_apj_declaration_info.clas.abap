*&---------------------------------------------------------------------*
*& Enhancement zcl_otc_apj_declaration_info                            *
*&---------------------------------------------------------------------*
*& Title        :  Declaration info from S4H to LMD
*& Item Ref     :  ATG-OTC-I0009-Declaration info from S4H to LMD
*& Date         :  07/17/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
CLASS zcl_otc_apj_declaration_info DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES if_bali_free_text_setter .
    ALIASES gty_text
      FOR if_bali_free_text_setter~ty_text .

    DATA :GO_LOG TYPE REF TO if_bali_log.
    METHODS add_text_to_log IMPORTING iv_text TYPE gty_text.
PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_OTC_APJ_DECLARATION_INFO IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
*&---------------------------------------------------------------------*
*& Method if_apj_dt_exec_object~get_parameters                         *
*&---------------------------------------------------------------------*
*& Title        :  Get Parameters
*& Item Ref     :  ATG-OTC-I0009-Declaration info from S4H to LMD
*& Date         :  07/17/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

    et_parameter_def = VALUE #(
       ( selname = 'P_SO' kind = if_apj_dt_exec_object=>parameter datatype = 'C' length = 4 param_text = 'Sales Organization' changeable_ind = abap_true )
       ( selname = 'P_CR' kind = if_apj_dt_exec_object=>parameter datatype = 'C' length = 10 param_text = 'Carrier BP' changeable_ind = abap_true list_ind = abap_true )
       ( selname = 'P_CD' kind = if_apj_dt_exec_object=>parameter datatype = 'D' length = 8 param_text = 'Creation Date'  changeable_ind = abap_true )
     ).

  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
*&---------------------------------------------------------------------*
*& Method if_apj_rt_exec_object~execute                                *
*&---------------------------------------------------------------------*
*& Title        :  Execute
*& Item Ref     :  ATG-OTC-I0009-Declaration info from S4H to LMD
*& Date         :  07/17/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

    DATA : lo_bp_decl_info_obj TYPE REF TO zcl_bp_decl_info,
           lv_vkorg            TYPE vkorg,
           lv_kunnr            TYPE kunnr,
           lv_date             TYPE d,
*           lv_current_time   TYPE tims,
*           lv_previous_time  TYPE tims,
           " Send email
           lo_decl_email_obj   TYPE REF TO zcl_otc_declaration_email,
           lt_declarat_info    TYPE zotcdeclarainfo_t,
           lv_from_time        TYPE t, "sy-uzeit,
           lv_to_time          TYPE t, "sy-uzeit.
           lv_flag             TYPE boolean_flg.
*           bali_log_inst TYPE any.

    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_SO'.
          lv_vkorg = ls_parameter-low.
        WHEN 'P_CR'.
          lv_kunnr = ls_parameter-low.
        WHEN 'P_CD'.
          lv_date = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    TRY.
        " if we are running in background, we create application log
        go_log = cl_bali_log=>create_with_header(
                 cl_bali_header_setter=>create( object = 'ZOTC_E_LOG_OB_I0009'
                 subobject = 'ZOTC_SUB_I0009'
                 external_id = 'External ID' ) ).
        add_text_to_log( 'start job' ).
        FINAL(lv_log_handle) = go_log->get_handle( ).
        add_text_to_log( |log handle: { lv_log_handle }| ).

        " Get current system timestamp
*    lv_current_time = cl_abap_context_info=>get_system_time( ).


*    " Subtract 1 hour (3600 seconds)
        SELECT SINGLE * FROM z_i_ca_parameter  WHERE ricefid = 'OTC-E0040'
         AND   actioncode = 'APPLICATIONJOB' AND   propname1 = 'MINUTES' AND   propertydata = 'X'
         INTO @DATA(lv_min).
        IF sy-subrc = 0.
          lv_flag = abap_true.
        ENDIF.
**        lv_to_time = sy-uzeit.
**        lv_from_time = sy-uzeit - 1800 .
*          lv_to_time = sy-uzeit. " -SH cloud
*          lv_from_time = sy-uzeit - 1800 . " -SH cloud

        " +SH cloud St R
        " 1) Get current UTC timestamp (released built-ins)
        DATA(now_utc)  = utclong_current( ).                  " current UTC
        " 2) Subtract 1800 seconds (30 mins) in UTC
        DATA(from_utc) = utclong_add( val = now_utc seconds = -1800 ).
        TRY.
            DATA(user_tz)  = cl_abap_context_info=>get_user_time_zone( ). " e.g. 'UTC+5:30'
            CONVERT UTCLONG now_utc  INTO DATE DATA(lv_to_date_dummy)   TIME lv_to_time   TIME ZONE user_tz.
            CONVERT UTCLONG from_utc INTO DATE DATA(lv_from_date_dummy) TIME lv_from_time TIME ZONE user_tz.
          CATCH cx_abap_context_info_error INTO DATA(lx_bali).
        ENDTRY.
        " +SH cloud En R

        " Get data from CDS
        SELECT * FROM z_r_otc_decl_info
        WHERE createdon = @lv_date
        AND createdat BETWEEN @lv_from_time AND @lv_to_time
        AND jobstatus EQ ' '
        INTO TABLE @DATA(lt_result).

        IF sy-subrc = 0.

          IF lt_result IS NOT INITIAL.

            lt_declarat_info = CORRESPONDING #( lt_result ).

            CREATE OBJECT lo_decl_email_obj.

            " Call excel attachment sending part with declaration Info
            lo_decl_email_obj->process_declaration_excel(
              it_declarat_info = lt_declarat_info
              iv_isbg          = 'X'
            ).


            add_text_to_log( |EMail Sent Successfully| ).


            LOOP AT lt_result ASSIGNING FIELD-SYMBOL(<lf_result>).
              UPDATE zotc_declare_inf
                SET job_scheduled = 'X'
                WHERE delivery     = @<lf_result>-delivery
                  AND invoice_no   = @<lf_result>-invopiceno
                  AND dec_version  = @<lf_result>-vesion
                  AND dec_status   = @<lf_result>-declarationstatus
                  AND dec_datest   = @<lf_result>-declarationdate.
              IF sy-subrc = 0.
                lv_flag = abap_true.
              ENDIF.
            ENDLOOP.



          ELSE.
*          lv_from_time =  lv_previous_time.
*          lv_to_time   = lv_current_time.
            add_text_to_log( |NO Records Found Between { lv_date }:{ lv_from_time } - { lv_to_time }| ).


          ENDIF.
        ENDIF.

        add_text_to_log( |job finished| ).

      CATCH cx_bali_runtime INTO DATA(lx_bali_exception).

        DATA(lv_log_exception) = lx_bali_exception->get_text(  ).
        RAISE EXCEPTION TYPE cx_apj_rt_content
          EXPORTING
            previous = lx_bali_exception.

    ENDTRY.

*    TRY.


*        DATA(l_log) = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZOTC_E_LOG_OB_I0009'
*                                                                                      subobject = 'ZOTC_SUB_I0009'
*                                                                                      external_id = 'External ID' ) ).
*
*        DATA(lv_free_text) = cl_bali_free_text_setter=>create( severity =
*                                     if_bali_constants=>c_severity_information
*                                     text = 'Job Started' ).
*
*        l_log->add_item( item = lv_free_text ).
*
*        cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
*        COMMIT WORK.

*      CATCH cx_bali_runtime INTO DATA(l_exception).
**        out->write( l_exception->get_text(  ) ).
*    ENDTRY.

  ENDMETHOD.


  METHOD add_text_to_log.
    " running in background for foreground...
    IF sy-batch = abap_true.
      TRY.
          " background - create text object for log
          DATA(lv_o_go_log_free_text) =
            cl_bali_free_text_setter=>create(
              severity = if_bali_constants=>c_severity_status
              text = iv_text ).
          lv_o_go_log_free_text->set_detail_level( detail_level = '1' ).
          " add text object to log
          go_log->add_item( item = lv_o_go_log_free_text ).
          " save log
          cl_bali_log_db=>get_instance( )->save_log(
            log = go_log
            assign_to_current_appl_job = abap_true ).
        CATCH cx_bali_runtime INTO DATA(lx_bali).
      ENDTRY.
    ENDIF.
  ENDMETHOD.
  METHOD IF_BALI_ITEM_SETTER~CHECK_PASSING_ITEM_FILTER.

  ENDMETHOD.

  METHOD IF_BALI_FREE_TEXT_SETTER~GET_ALL_VALUES.

  ENDMETHOD.

  METHOD IF_BALI_FREE_TEXT_SETTER~SET_DETAIL_LEVEL.

  ENDMETHOD.

  METHOD IF_BALI_FREE_TEXT_SETTER~SET_TEXT.

  ENDMETHOD.

ENDCLASS.
