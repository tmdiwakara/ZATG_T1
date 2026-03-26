*&---------------------------------------------------------------------*
*& Interface - Material master outbound (HTS CODES) Integration from
*&           S4/HANA to Vendor Portal.                                 *
*&---------------------------------------------------------------------*
*& Title        :  Class for calling SOAP Outbound by an Application Job
*& Item Ref     :  MDM_MDA-OB-I0061
*& Date         :  02/28/2025
*& Author       :  A.A.Vidura/TM6532
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #  Description                   *
*&---------------------------------------------------------------------*
*& 02/28/2025   A.A. Vidura   DS4K901005 DEV:MDA-OB-10061-HTS Code-R2  *
*&---------------------------------------------------------------------*
CLASS zcl_mda_apj_synchtscodes DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: gty_r_htscodes_t TYPE STANDARD TABLE OF z_r_mda_htscodes WITH EMPTY KEY,
           BEGIN OF gty_htscode_s,
             htscode TYPE z_c_mda_htscodes-htscode,
           END OF gty_htscode_s,
           gty_htscode_t TYPE STANDARD TABLE OF gty_htscode_s.
    .

    CLASS-METHODS
      send_htscode IMPORTING it_htscodes TYPE  gty_r_htscodes_t
                   EXPORTING es_response TYPE zmda_req_in
                   RAISING
                             cx_ai_system_fault.
    CLASS-METHODS
      get_concat_hts_codes IMPORTING it_htscodes             TYPE  gty_r_htscodes_t
                           RETURNING VALUE(rv_concat_result) TYPE string.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.


    METHODS get_inputvals IMPORTING it_params          TYPE if_apj_rt_exec_object=>tt_templ_val
                          EXPORTING VALUE(ev_date)     TYPE d
                                    VALUE(ev_time)     TYPE t
                                    VALUE(ev_checkbox) TYPE abap_bool  .

    METHODS get_saved_lastsync_datetime RETURNING VALUE(rv_time_stamp) TYPE timestamp.
    METHODS save_lastsynctime IMPORTING
                                iv_job_status      TYPE string
                                iv_save_datetime_x TYPE if_abap_behv=>t_xflag DEFAULT if_abap_behv=>mk-off
                                iv_noofrecords     TYPE  i.
ENDCLASS.



CLASS zcl_mda_apj_synchtscodes IMPLEMENTATION.
  METHOD if_apj_dt_exec_object~get_parameters.
    " Below Parameters Are For Testing Only
    " Return the supported selection parameters here
    et_parameter_def = VALUE #(
      ( selname = zcl_atg_mdm_constants=>gc_i0061_p_date kind = if_apj_dt_exec_object=>select_option     datatype = 'D' length = 8 param_text = zcl_atg_mdm_constants=>gc_i0061_p_date_text   changeable_ind = abap_true  )
      ( selname = zcl_atg_mdm_constants=>gc_i0061_p_time kind = if_apj_dt_exec_object=>select_option     datatype = 'T' param_text = zcl_atg_mdm_constants=>gc_i0061_p_time_text   changeable_ind = abap_true )
      ( selname = zcl_atg_mdm_constants=>gc_i0061_p_chkb kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length = 1 param_text = zcl_atg_mdm_constants=>gc_i0061_p_chkb_text checkbox_ind = abap_true changeable_ind = abap_true )

    ).
    " Below Parameters Are For Testing Only
    " Return the default parameters values here
    et_parameter_val = VALUE #(
      ( selname = zcl_atg_mdm_constants=>gc_i0061_p_date kind = if_apj_dt_exec_object=>select_option     sign = 'I' option = 'EQ' )
      ( selname = zcl_atg_mdm_constants=>gc_i0061_p_time kind = if_apj_dt_exec_object=>select_option     sign = 'I' option = 'EQ' )
      ( selname = zcl_atg_mdm_constants=>gc_i0061_p_chkb kind = if_apj_dt_exec_object=>parameter     sign = 'I' option = 'EQ' low = '' )

    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    " Started Syncing Job
    DATA(lo_log) = NEW zcl_mda_applog( io_object =
                             zcl_atg_mdm_constants=>gc_i0061_log_object io_subobject = zcl_atg_mdm_constants=>gc_i0061_sub_object  ).

    lo_log->save_message_log( io_message = NEW zcl_mda_message( zcl_mda_message=>message_type-job_started ) ).


    DATA:
      lv_dat        TYPE d,
      lv_tim        TYPE t,
      lv_time_stamp TYPE timestamp.

    " Get time and date from aplication job input screen - For Testing Only
    get_inputvals( EXPORTING it_params = it_parameters IMPORTING ev_date = lv_dat ev_time = lv_tim ev_checkbox = DATA(lv_checkbox_clicked) ).

    " Use the last sync time and date from from input screen
    IF lv_checkbox_clicked EQ abap_true .
      " Combine time and date into timestamp
      TRY.

          CONVERT DATE lv_dat TIME lv_tim
                  INTO TIME STAMP lv_time_stamp TIME ZONE cl_abap_context_info=>get_user_time_zone(  ).

        CATCH cx_abap_context_info_error.

      ENDTRY.
    ENDIF.

    " Use the last sync time and date from from DB
    IF lv_checkbox_clicked NE abap_true .
      lv_time_stamp =  get_saved_lastsync_datetime( ).


    ENDIF.

    " Retrieve hts codes using the timestamp
                                                         "#EC CI_SUBRC.
    DATA(lt_htscodes) = zcl_mda_gethtscodes_t2=>get_htscodes_by_timestamp( EXPORTING iv_timestamp = lv_time_stamp ).

    " Send codes to CPI
    IF lt_htscodes IS NOT INITIAL.
      TRY.
          send_htscode( EXPORTING it_htscodes = lt_htscodes IMPORTING es_response = DATA(ls_response) ).

          IF ls_response IS NOT INITIAL.
            "Success : save last sync time/date time to db

            IF ls_response-req_in-status = zcl_atg_mdm_constants=>gc_i0061_cpi_success_200.

              save_lastsynctime( iv_noofrecords = lines( lt_htscodes ) iv_job_status = zcl_atg_mdm_constants=>gc_i0061_s_message iv_save_datetime_x = if_abap_behv=>mk-on ).

              lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_sync_success ) ).
              lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_sync_records )->set_severity( if_abap_behv_message=>severity-success )->set_vars( |{ lines( lt_htscodes ) }| ) ).
              lo_log->save_text_log( iv_severity = if_bali_constants=>c_severity_status iv_text = get_concat_hts_codes( it_htscodes = CORRESPONDING #( lt_htscodes ) ) ).
              lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_ended )->set_severity( if_abap_behv_message=>severity-success ) ).
            ENDIF.
          ELSE.
            "Error : save last execution time to db
            save_lastsynctime( iv_noofrecords = lines( lt_htscodes )  iv_job_status = zcl_atg_mdm_constants=>gc_i0061_f_message iv_save_datetime_x = if_abap_behv=>mk-off ).

            lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_sync_fail ) ).
            lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_sync_records )->set_severity( if_abap_behv_message=>severity-error )->set_vars( |{ lines( lt_htscodes ) }| ) ).
            lo_log->save_text_log( iv_severity = if_bali_constants=>c_severity_error iv_text = get_concat_hts_codes( it_htscodes = CORRESPONDING #( lt_htscodes ) ) ).
            lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_ended )->set_severity( if_abap_behv_message=>severity-error ) ).
          ENDIF.

        CATCH cx_ai_system_fault INTO DATA(lx_ai_system_fault).
          save_lastsynctime( iv_noofrecords = lines( lt_htscodes ) iv_job_status = zcl_atg_mdm_constants=>gc_i0061_f_message iv_save_datetime_x = if_abap_behv=>mk-off ).
          lo_log->save_text_log(  iv_severity =  if_bali_constants=>c_severity_error iv_text = lx_ai_system_fault->errortext ).
          lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_sync_fail )->set_severity( if_abap_behv_message=>severity-error )->set_vars( |{ lines( lt_htscodes ) }| ) ).
          lo_log->save_text_log( iv_severity = if_bali_constants=>c_severity_error iv_text = get_concat_hts_codes( it_htscodes = CORRESPONDING #( lt_htscodes ) ) ).
          lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_ended )->set_severity( if_abap_behv_message=>severity-error ) ).

      ENDTRY.
    ELSE.
      " No records to send. Exit
      save_lastsynctime( iv_noofrecords = lines( lt_htscodes ) iv_job_status = zcl_atg_mdm_constants=>gc_i0061_s_message iv_save_datetime_x = if_abap_behv=>mk-on ).
      lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-no_records ) ).
      lo_log->save_message_log( NEW zcl_mda_message( zcl_mda_message=>message_type-job_ended )->set_severity( if_abap_behv_message=>severity-success ) ).

      RETURN.
    ENDIF.
    " Exit Job
  ENDMETHOD.

  METHOD send_htscode.

    DATA: lo_proxy       TYPE REF TO zmda_co_hts_code_out,
          lo_destination TYPE REF TO lcl_destination.

    " Destination has to be passed as an interface object

    lo_destination = NEW lcl_destination(  ).
    lo_proxy = NEW zmda_co_hts_code_out( destination = lo_destination ).

    " Calling proxy class
    lo_proxy->send_hts_code( EXPORTING output = VALUE #( req_out = VALUE #( items =  VALUE #( FOR ls_hts IN it_htscodes ( hts_code = ls_hts-htscode hts_desc = ls_hts-htsdesc ) )  ) )
IMPORTING input = es_response  ).
    " Need commit work for asynchronous soap calls.
    "COMMIT WORK.
  ENDMETHOD.

  METHOD save_lastsynctime.

    DATA:
      lv_dat TYPE d,
      lv_tim TYPE t.
    TRY.
        " get current s4 time/date
        lv_tim = cl_abap_context_info=>get_system_time(  ).
        lv_dat = cl_abap_context_info=>get_system_date( ).

        " save the time in last sync time param
        " save the date in last sync date param

        MODIFY ENTITY zr_ca_sync_info
        UPDATE
        FROM VALUE #( (   %key = VALUE #( eventtype = zcl_atg_mdm_constants=>gc_i0061_event_type object = zcl_atg_mdm_constants=>gc_i0061_data_object wricef = zcl_atg_mdm_constants=>gc_i0061_wricef )  executiontime = lv_tim status = iv_job_status
                                 messagetext = iv_job_status norecords = iv_noofrecords lastsyncdate = lv_dat lastsynctime = lv_tim
                           %control = VALUE #(
                             executiontime    = if_abap_behv=>mk-on
                             messagetext    = if_abap_behv=>mk-on
                             status    = if_abap_behv=>mk-on
                             norecords    = if_abap_behv=>mk-on
                             lastsyncdate    = iv_save_datetime_x
                             lastsynctime    = iv_save_datetime_x ) ) )

        MAPPED DATA(ls_result)
        FAILED DATA(ls_fail)
        REPORTED DATA(ls_reported).
        COMMIT ENTITIES.

      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.


  ENDMETHOD.

  METHOD get_concat_hts_codes.

    DATA: lt_hts TYPE gty_htscode_t.
    lt_hts = CORRESPONDING #( it_htscodes ).
    CONCATENATE LINES OF lt_hts INTO rv_concat_result SEPARATED BY ' , '.
    rv_concat_result = '[' && rv_concat_result && ']'.

  ENDMETHOD.

  METHOD get_inputvals.

    LOOP AT it_params INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN zcl_atg_mdm_constants=>gc_i0061_p_date.
          ev_date = ls_parameter-low.
        WHEN zcl_atg_mdm_constants=>gc_i0061_p_time.
          ev_time = ls_parameter-low.
        WHEN zcl_atg_mdm_constants=>gc_i0061_p_chkb.
          ev_checkbox = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_saved_lastsync_datetime.
    " get saved last sync time

    READ ENTITIES OF zr_ca_sync_info
    ENTITY  syncinfo
    FIELDS ( lastsynctime lastsyncdate )
    WITH VALUE #( ( %tky = VALUE #( wricef = zcl_atg_mdm_constants=>gc_i0061_wricef eventtype = zcl_atg_mdm_constants=>gc_i0061_event_type object = zcl_atg_mdm_constants=>gc_i0061_data_object )  ) )
    RESULT DATA(ls_result)
    FAILED DATA(ls_failed)
    REPORTED DATA(ls_reported).

    DATA:
      lv_dat TYPE cl_abap_context_info=>ty_system_date,
      lv_tim TYPE cl_abap_context_info=>ty_system_time
      .
    " If Param last sync time doesn't exist, create Param
    IF ls_result IS INITIAL.
      " get current s4 date and time in UTC
      lv_tim = cl_abap_context_info=>get_system_time(  ).
      lv_dat = cl_abap_context_info=>get_system_date( ).

      "set the last sync time to be 30 mins earlier time from current time
      lv_tim = lv_tim - 1800.

      " create the param in DB
      MODIFY ENTITY zr_ca_sync_info
      CREATE
      AUTO FILL CID SET FIELDS WITH VALUE #( (  %data = VALUE #( %key = VALUE #( eventtype = zcl_atg_mdm_constants=>gc_i0061_event_type object = zcl_atg_mdm_constants=>gc_i0061_data_object wricef = zcl_atg_mdm_constants=>gc_i0061_wricef ) ) lastsynctime
= lv_tim lastsyncdate = lv_dat ) )

      MAPPED DATA(ls_res)
      FAILED DATA(ls_fail)
      REPORTED DATA(ls_rep).
      COMMIT ENTITIES.
    ELSE.

      lv_dat = ls_result[ 1 ]-lastsyncdate.
      lv_tim = ls_result[ 1 ]-lastsynctime.
    ENDIF.

*    ev_lastsync_date = lv_dat.
*    ev_lastsync_time = lv_tim.

    TRY.
        " get timestamp in utc
        CONVERT DATE lv_dat TIME lv_tim
                INTO TIME STAMP rv_time_stamp TIME ZONE space.

      CATCH cx_abap_context_info_error.

    ENDTRY.

    RETURN rv_time_stamp.

  ENDMETHOD.

ENDCLASS.
