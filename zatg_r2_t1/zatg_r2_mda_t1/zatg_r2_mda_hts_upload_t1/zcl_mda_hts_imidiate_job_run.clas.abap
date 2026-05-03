CLASS zcl_mda_hts_imidiate_job_run DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
    DATA : out TYPE REF TO if_oo_adt_classrun_out.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_mda_hts_imidiate_job_run IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    data lv_job_text type cl_apj_rt_api=>ty_job_text value 'HTS Code Sync with Uploads_main'.

    data lv_template_name type cl_apj_rt_api=>ty_template_name.

    data ls_start_info type cl_apj_rt_api=>ty_start_info.
    data ls_scheduling_info type cl_apj_rt_api=>ty_scheduling_info.
    data ls_end_info type cl_apj_rt_api=>ty_end_info.

    data lt_job_parameters type cl_apj_rt_api=>tt_job_parameter_value.
    data ls_job_parameters type cl_apj_rt_api=>ty_job_parameter_value.
    data ls_value type cl_apj_rt_api=>ty_value_range.

    data lv_jobname type cl_apj_rt_api=>ty_jobname.
    data lv_jobcount type cl_apj_rt_api=>ty_jobcount.

    data lv_status type cl_apj_rt_api=>ty_job_status.
    data lv_statustext type cl_apj_rt_api=>ty_job_status_text.

    data lv_txt type string.
    data ls_ret type bapiret2.

        lv_template_name = 'Z_MDA_HTS_IMIDIATE_JOB_TEMPLATE'.
        "lv_template_name = 'Z_MDA_HTS_APP_JOB_TEMPLATE'.
        ls_start_info-start_immediately = abap_true.
        get time stamp field data(ls_ts1).
        data(ls_ts2) = cl_abap_tstmp=>add( tstmp = ls_ts1
                                       secs  = 120 ).

    ls_start_info-timestamp = ls_ts1.

     ls_end_info-type = 'NUM'.
    ls_end_info-max_iterations = 3.

    TRY.
        cl_apj_rt_api=>schedule_job(
              EXPORTING
                iv_job_template_name   = lv_template_name
                iv_job_text            = lv_job_text
                is_start_info          = ls_start_info
                is_scheduling_info     = ls_scheduling_info
                is_end_info            = ls_end_info
                it_job_parameter_value = lt_job_parameters
              IMPORTING
                ev_jobname             = lv_jobname
                ev_jobcount            = lv_jobcount
            ).
      CATCH cx_apj_rt into data(lo_ex) .
        "handle exception
    ENDTRY.

        TRY.
            cl_apj_rt_api=>get_job_status(
              EXPORTING
                iv_jobname         = lv_jobname
                iv_jobcount        = lv_jobcount
              IMPORTING
                ev_job_status      = lv_status
                ev_job_status_text = lv_statustext
            ).
          CATCH cx_apj_rt.
            "handle exception
        ENDTRY.
        me->out = out.

  ENDMETHOD.
ENDCLASS.
