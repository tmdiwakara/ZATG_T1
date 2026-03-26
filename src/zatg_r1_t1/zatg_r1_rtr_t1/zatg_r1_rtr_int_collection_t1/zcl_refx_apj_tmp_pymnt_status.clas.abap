CLASS zcl_refx_apj_tmp_pymnt_status DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_REFX_APJ_TMP_PYMNT_STATUS IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : REFX_RE-OB-I0013                                                *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Hiren Kalsariya-Rizing                                          *&
*& Date             : 18/06/2025                                                      *&
*& Description      : Application Job Template class for                              *&
*&                    send Payment document status to sales force                     *&
*&------------------------------------------------------------------------------------*&

*Generate/Create all the required components(Job Catalogue, Job Template) for a Application Job
    DATA(lo_dt) = cl_apj_dt_create_content=>get_instance( ).

    " Create job catalog entry (corresponds to the former report incl. selection parameters)
    " Provided implementation class iv_class_name shall implement two interfaces:
    " - if_apj_dt_exec_object to provide the definition of all supported selection parameters of the job
    "   (corresponds to the former report selection parameters) and to provide the actual default values
    " - if_apj_rt_exec_object to implement the job execution
    TRY.
        lo_dt->create_job_cat_entry(
            iv_catalog_name       = zcl_atg_refx_constants=>gc_catalog_name
            iv_class_name         = zcl_atg_refx_constants=>gc_class_name
            iv_text               = zcl_atg_refx_constants=>gc_catalog_text
            iv_catalog_entry_type = cl_apj_dt_create_content=>class_based
            iv_transport_request  = zcl_atg_refx_constants=>gc_transport_request
            iv_package            = zcl_atg_refx_constants=>gc_package
        ).
        out->write( zcl_atg_refx_constants=>gc_catalog_creation_suecess ).

      CATCH cx_apj_dt_content INTO DATA(lx_apj_dt_content).
        out->write( |{ zcl_atg_refx_constants=>gc_catalog_creation_fail }  { lx_apj_dt_content->get_text( ) } | ).
    ENDTRY.

    " Create job template (corresponds to the former system selection variant) which is mandatory
    " to select the job later on in the Fiori app to schedule the job
    DATA lt_parameters TYPE if_apj_dt_exec_object=>tt_templ_val.

    NEW zcl_refx_apj_bslo_pymnt_status( )->if_apj_dt_exec_object~get_parameters(
      IMPORTING
        et_parameter_val = lt_parameters
    ).

    TRY.
        lo_dt->create_job_template_entry(
            iv_template_name     = zcl_atg_refx_constants=>gc_template_name
            iv_catalog_name      = zcl_atg_refx_constants=>gc_catalog_name
            iv_text              = zcl_atg_refx_constants=>gc_template_text
            it_parameters        = lt_parameters
            iv_transport_request = zcl_atg_refx_constants=>gc_transport_request
            iv_package           = zcl_atg_refx_constants=>gc_package
        ).
        out->write( zcl_atg_refx_constants=>gc_template_creation_suecess ).

      CATCH cx_apj_dt_content INTO lx_apj_dt_content.
        out->write( | { zcl_atg_refx_constants=>gc_template_creation_fail } { lx_apj_dt_content->get_text( ) }| ).
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
