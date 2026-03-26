class ZCL_RET_JOB_CTLOG_SOGAP definition
  public
  final
  create public .

public section.

  interfaces IF_OO_ADT_CLASSRUN .

  constants GC_CATLOG_NAME TYPE c LENGTH 40 value 'ZCAT_RET_SEND_GAP' ##NO_TEXT.
  constants GC_CATLOG_DESC TYPE c LENGTH 40 value 'Job Catalog for sending data to GAP' ##NO_TEXT.
  constants GC_CATLOG_CLZ TYPE c LENGTH 30 value 'ZCL_RET_GAP_BGSCH' ##NO_TEXT.
  constants GC_TEMPLATE_NAME type CL_APJ_DT_CREATE_CONTENT=>TY_TEMPLATE_NAME value 'ZTMP_RET_GAP_BGSCH' ##NO_TEXT.
  constants GC_TEMPLATE_TEXT type CL_APJ_DT_CREATE_CONTENT=>TY_TEXT value 'Job Template for sending data to GAP' ##NO_TEXT.
  constants GC_TR_NUMBER TYPE c LENGTH 20 value 'DS4K904780' ##NO_TEXT.
  constants GC_PACKAGE TYPE c LENGTH 30 value 'ZATG_R2_RET_OB_SO_GAP_T1' ##NO_TEXT.
  constants GC_PASS type STRING value 'Job catalog entry created successfully' ##NO_TEXT.
  constants GC_FAIL type STRING value 'Creation of job catalog entry failed:' ##NO_TEXT.
  constants GC_PASS_TMP type STRING value 'Job template created successfully' ##NO_TEXT.
  constants GC_FAIL_TMP type STRING value 'Creation of job template failed:' ##NO_TEXT.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_RET_JOB_CTLOG_SOGAP IMPLEMENTATION.


 METHOD if_oo_adt_classrun~main.
*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : RTL-OB-I0033                                                    *&
*& Program Name     : -                                                               *&
*& Author           : Sandeep-Rizing(TM6702)                                          *&
*& Func owner       : Pavan Pola -Rizing                                              *&
*& Date             : 17/09/2025                                                      *&
*& Description      : Application Job Business logic class for                        *&
*&                    sending SOD, SD, Sales, Inventory, Loc & Div to GAP B2B         *&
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
           iv_catalog_name       = zcl_ret_job_ctlog_sogap=>gc_catlog_name
           iv_class_name         = zcl_ret_job_ctlog_sogap=>gc_catlog_clz
           iv_text               = zcl_ret_job_ctlog_sogap=>gc_catlog_desc
           iv_catalog_entry_type = cl_apj_dt_create_content=>class_based
           iv_transport_request  = zcl_ret_job_ctlog_sogap=>gc_tr_number
           iv_package            = zcl_ret_job_ctlog_sogap=>gc_package
       ).
       out->write( zcl_ret_job_ctlog_sogap=>gc_pass ).

     CATCH cx_apj_dt_content INTO DATA(lx_apj_dt_content).
       out->write( |{ zcl_ret_job_ctlog_sogap=>gc_fail } { lx_apj_dt_content->get_text( ) }| ).
   ENDTRY.

   " Create job template (corresponds to the former system selection variant) which is mandatory
   " to select the job later on in the Fiori app to schedule the job
   DATA lt_parameters TYPE if_apj_dt_exec_object=>tt_templ_val.

   NEW zcl_ret_gap_bgsch( )->if_apj_dt_exec_object~get_parameters(
     IMPORTING
       et_parameter_val = lt_parameters
   ).

   TRY.
       lo_dt->create_job_template_entry(
           iv_template_name     = zcl_ret_job_ctlog_sogap=>gc_template_name
           iv_catalog_name      = zcl_ret_job_ctlog_sogap=>gc_catlog_name
           iv_text              = zcl_ret_job_ctlog_sogap=>gc_template_text
           it_parameters        = lt_parameters
           iv_transport_request = zcl_ret_job_ctlog_sogap=>gc_tr_number
           iv_package           = zcl_ret_job_ctlog_sogap=>gc_package
       ).
       out->write( zcl_ret_job_ctlog_sogap=>gc_pass_tmp ).

     CATCH cx_apj_dt_content INTO lx_apj_dt_content.
       out->write( |{ zcl_ret_job_ctlog_sogap=>gc_fail_tmp } { lx_apj_dt_content->get_text( ) }| ).
       RETURN.
   ENDTRY.
 ENDMETHOD.
ENDCLASS.
