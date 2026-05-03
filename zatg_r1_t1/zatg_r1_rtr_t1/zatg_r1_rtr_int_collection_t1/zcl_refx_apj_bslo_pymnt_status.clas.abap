CLASS zcl_refx_apj_bslo_pymnt_status DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

    DATA : gv_date TYPE zd_gdatu.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_REFX_APJ_BSLO_PYMNT_STATUS IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : REFX_RE-OB-I0013                                                *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Hiren Kalsariya-Rizing                                          *&
*& Date             : 18/06/2025                                                      *&
*& Description      : Application Job Template class for                              *&
*&                    send Payment document status to sales force                     *&
*&------------------------------------------------------------------------------------*&

    DATA lv_date TYPE zd_gdatu.

    " Design/Create application job selection screen paramaters. Return the supported selection parameters here.
    " When creating selection parameteres use parameter name length maximum as 8
    et_parameter_def = VALUE #(
      ( selname         = zcl_atg_refx_constants=>gc_apj_sel_param_comp
        kind            = if_apj_dt_exec_object=>select_option
        datatype        = 'C'
        length          = 4
        param_text      = zcl_atg_refx_constants=>gc_apj_sel_param_compdesc
        lowercase_ind   = abap_true
        changeable_ind  = abap_true )

*      ( selname         = zcl_atg_refx_constants=>gc_apj_sel_param_date
*        kind            = if_apj_dt_exec_object=>select_option
*        datatype        = 'DATS'
*        length          = 8
*        param_text      = zcl_atg_refx_constants=>gc_apj_sel_param_datedesc
*        lowercase_ind   = abap_true
*        changeable_ind  = abap_true )
      ).
*
*    " Get system date
*    CLEAR : lv_date.
*    lv_date = cl_abap_context_info=>get_system_date( )." - 1.
*    SHIFT lv_date LEFT DELETING LEADING space.
*    gv_date = lv_date.
*
*    " Return the default parameters values here
*    et_parameter_val = VALUE #(
*        (   selname = zcl_atg_refx_constants=>gc_apj_sel_param_date
*            kind    = if_apj_dt_exec_object=>select_option
*            sign    = 'I'
*            option  = 'EQ'
*            low     = lv_date )
*    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : REFX_RE-OB-I0013                                                *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Hiren Kalsariya-Rizing                                          *&
*& Date             : 18/06/2025                                                      *&
*& Description      : Application Job Template class for                              *&
*&                    send Payment document status to sales force                     *&
*&------------------------------------------------------------------------------------*&

    DATA: lv_err_text(200)  TYPE c.


*Display job started message
    TRY.
        DATA(lo_log) = cl_bali_log=>create_with_header( cl_bali_header_setter=>create(
        object = zcl_atg_refx_constants=>gc_error_log_object
        subobject = zcl_atg_refx_constants=>gc_error_sub_object
        external_id = zcl_atg_refx_constants=>gc_error_log_external ) ).


        DATA(lv_free_text) = cl_bali_free_text_setter=>create( severity =
                                     if_bali_constants=>c_severity_information
                                     text = zcl_atg_refx_constants=>gc_job_started ).


        lo_log->add_item( item = lv_free_text ).

        cl_bali_log_db=>get_instance( )->save_log( log = lo_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(lo_exception).
*        out->write( lo_exception->get_text(  ) ).
    ENDTRY.

    TRY.

        "Pass application job selection screen values
        zcl_refx_pymnt_status=>get_instance( )->get_application_job_info(
                                  it_sel_data = it_parameters[]
                                 ).


      CATCH cx_ai_system_fault INTO DATA(lx_ai_system_fault).

*Display error message when calling proxy
        DATA(lv_error_txt) = lx_ai_system_fault->errortext.
        lv_err_text = lv_error_txt.

        TRY.
            lo_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create(
                                                     object = zcl_atg_refx_constants=>gc_error_log_object
                                                     subobject = zcl_atg_refx_constants=>gc_error_sub_object
                                                     external_id = zcl_atg_refx_constants=>gc_error_log_external ) ).
            CLEAR : lv_free_text.
            lv_free_text = cl_bali_free_text_setter=>create( severity =
                                 if_bali_constants=>c_severity_information
                                 text = lv_err_text ).

            lo_log->add_item( item = lv_free_text ).
            cl_bali_log_db=>get_instance( )->save_log( log = lo_log assign_to_current_appl_job = abap_true ).
            COMMIT WORK.

          CATCH cx_bali_runtime INTO lo_exception.
*        out->write( lo_exception->get_text(  ) ).
        ENDTRY.

    ENDTRY.

*Display job finished message
    TRY.
        lo_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create(
        object = zcl_atg_refx_constants=>gc_error_log_object
        subobject = zcl_atg_refx_constants=>gc_error_sub_object
        external_id = zcl_atg_refx_constants=>gc_error_log_external ) ).


        lv_free_text = cl_bali_free_text_setter=>create( severity =
                                     if_bali_constants=>c_severity_information
                                     text = zcl_atg_refx_constants=>gc_job_finished ).

        lo_log->add_item( item = lv_free_text ).

        cl_bali_log_db=>get_instance( )->save_log( log = lo_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK.

      CATCH cx_bali_runtime INTO lo_exception.
*        out->write( lo_exception->get_text(  ) ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
