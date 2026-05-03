CLASS zcl_atg_refx_constants DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS gc_i0003_update TYPE string VALUE 'UP' ##NO_TEXT.
    CONSTANTS gc_i0003_create TYPE string VALUE 'CR' ##NO_TEXT.
*    CONSTANTS gv_i0003_evt_objkey TYPE SWFDNAME  VALUE '_EVT_OBJKEY'.
    CONSTANTS gc_i0003_b TYPE string VALUE 'B' ##NO_TEXT.
    CONSTANTS gc_i0003_appr TYPE string VALUE 'Appr' ##NO_TEXT.
    CONSTANTS gc_i0003_ib TYPE string VALUE 'IB' ##NO_TEXT.
    CONSTANTS gc_i0003_im TYPE string VALUE 'IM' ##NO_TEXT.
    CONSTANTS gc_i0003_unit_main_usage_code TYPE string VALUE 'Z00001' ##NO_TEXT.
    CONSTANTS gc_i0003_unit_function_code TYPE string VALUE 'Z00002' ##NO_TEXT.
    CONSTANTS gc_i0003_unit_category_code TYPE string VALUE 'Z00003' ##NO_TEXT.
    CONSTANTS gc_i0003_furnished_status_code TYPE string VALUE 'Z00004' ##NO_TEXT.
    CONSTANTS gc_i0003_meas_residential TYPE string VALUE 'Z001' ##NO_TEXT.
    CONSTANTS gc_i0003_meas_office TYPE string VALUE 'Z002' ##NO_TEXT.
    CONSTANTS gc_i0003_meas_retail TYPE string VALUE 'Z003' ##NO_TEXT.
    CONSTANTS gc_i0003_meas_common TYPE string VALUE 'Z004' ##NO_TEXT.
    CONSTANTS gc_i0003_meas_built_up_area TYPE string VALUE 'Z030' ##NO_TEXT.
    CONSTANTS gc_i0003_meas_leasable_area TYPE string VALUE 'Z031' ##NO_TEXT.
    CONSTANTS gc_i0003_r TYPE string VALUE 'R' ##NO_TEXT.
    CONSTANTS gc_i0003_u TYPE string VALUE 'U' ##NO_TEXT.
    CONSTANTS gc_i0003_ps TYPE string VALUE 'PS' ##NO_TEXT.
    CONSTANTS gc_i0003_rs TYPE string VALUE 'RS' ##NO_TEXT.
    CONSTANTS gc_i0003_process_code TYPE string VALUE 'BUILDING_RO' ##NO_TEXT.
    CONSTANTS gc_i0003_action_code TYPE string VALUE 'DISPLAY' ##NO_TEXT.
    CONSTANTS gc_i0003_prop_name TYPE string VALUE 'SAP_IS_USER' ##NO_TEXT.
    CONSTANTS gc_i0003_ricef_id TYPE string VALUE 'REFX-OB-I0003' ##NO_TEXT.
    CONSTANTS gc_i0003_changed TYPE string VALUE 'CHANGED' ##NO_TEXT.
    CONSTANTS gc_i0003_created TYPE string VALUE 'CREATED' ##NO_TEXT.
    CONSTANTS gc_i0003_changed_activity TYPE string VALUE '02' ##NO_TEXT.
    CONSTANTS gc_i0003_created_activity TYPE string VALUE '01' ##NO_TEXT.
    CONSTANTS gc_i0003_inst_class_name TYPE zchar32 VALUE 'ZCL_EAM_FL_EVENTS' ##NO_TEXT.
    CONSTANTS gc_i0003_enhid_building TYPE zca_enhid VALUE 'REFX-RE-OB-I0003-001' ##NO_TEXT.
    CONSTANTS gc_i0003_enhid_ro TYPE zca_enhid VALUE 'REFX-RE-OB-I0003-002' ##NO_TEXT.
    CONSTANTS gc_i0003_sf_id TYPE string VALUE 'ZZ_SF_RECORD_ID' ##NO_TEXT.
    CONSTANTS gc_i0003_building TYPE string VALUE 'REBD_REBU' ##NO_TEXT.
    CONSTANTS gc_i0003_appr_status TYPE string VALUE 'E0003' ##NO_TEXT.
    CONSTANTS gc_i0003_ro TYPE string VALUE 'REBD_RERO' ##NO_TEXT.
    CONSTANTS gc_f0001_butterfly_label TYPE string VALUE 'ZF_RET_BUTTERFLY_LABEL' ##NO_TEXT.
    CONSTANTS gc_re_0006_001 TYPE zca_enhid VALUE 'REFX-RE-0006_001' ##NO_TEXT.
    CONSTANTS gc_re_0006_002 TYPE zca_enhid VALUE 'REFX-RE-0006_002' ##NO_TEXT.
    CONSTANTS gc_re_e0011_trmtyp TYPE retmtermtype VALUE '1100' ##NO_TEXT.
    CONSTANTS gc_re_e0011_dtfrm TYPE retmtermvalidfrom VALUE '00000000' ##NO_TEXT.
*    CONSTANTS gc_procedure TYPE reraprocedure VALUE 'RETP' ##NO_TEXT.
    CONSTANTS gc_structure TYPE valuepart VALUE 'C_ACCIT' ##NO_TEXT.
    CONSTANTS gc_valuepart1 TYPE valuepart VALUE 'XREF2_HD' ##NO_TEXT.
    CONSTANTS gc_re_cn_0011_001 TYPE zca_enhid VALUE 'REFX-RE-E0011-001' ##NO_TEXT.
    CONSTANTS gc_re_of_0011_002 TYPE zca_enhid VALUE 'REFX-RE-E0011-002' ##NO_TEXT.
    CONSTANTS gc_re_0006 TYPE zca_enhid VALUE 'REFX-RE-0006' ##NO_TEXT.
    CONSTANTS gc_posting TYPE char7 VALUE 'POSTING' ##NO_TEXT.
    CONSTANTS gc_re_e0011_lang TYPE spras VALUE 'E' ##NO_TEXT.
    CONSTANTS gc_apj_sel_param_comp TYPE zchar8 VALUE 'P_COMP' ##NO_TEXT.
    CONSTANTS gc_apj_sel_param_date TYPE zchar8 VALUE 'P_DATE' ##NO_TEXT.
    CONSTANTS gc_apj_sel_param_compdesc TYPE zchar20 VALUE 'Company Code' ##NO_TEXT.
    CONSTANTS gc_apj_sel_param_datedesc TYPE zchar20 VALUE 'Posted On' ##NO_TEXT.
    CONSTANTS gc_error_log_object TYPE cl_bali_header_setter=>ty_object VALUE 'ZREFX_E_LOG_OB_I0013' ##NO_TEXT.
    CONSTANTS gc_error_sub_object TYPE cl_bali_header_setter=>ty_subobject VALUE 'ZREFX_SUB_I0013' ##NO_TEXT.
    CONSTANTS gc_error_log_external TYPE cl_bali_header_setter=>ty_external_id VALUE 'External ID' ##NO_TEXT.
    CONSTANTS gc_job_started TYPE zchar200 VALUE 'JOB HAS BEEN STARTED' ##NO_TEXT.
    CONSTANTS gc_job_finished TYPE zchar200 VALUE 'JOB HAS BEEN FINISHED SUCCESSFULLY' ##NO_TEXT.
    CONSTANTS gc_catalog_name TYPE cl_apj_dt_create_content=>ty_catalog_name VALUE 'ZCAT_APJ_REFX_PYMNT_STATUS' ##NO_TEXT.
    CONSTANTS gc_catalog_text TYPE cl_apj_dt_create_content=>ty_text VALUE 'JC_Payment Doc. Status-REFX-OB-I0013' ##NO_TEXT.
    CONSTANTS gc_class_name TYPE cl_apj_dt_create_content=>ty_class_name VALUE 'ZCL_REFX_APJ_BSLO_PYMNT_STATUS' ##NO_TEXT.
    CONSTANTS gc_template_name TYPE cl_apj_dt_create_content=>ty_template_name VALUE 'ZTMP_APJ_REFX_PYMNT_STATUS' ##NO_TEXT.
    CONSTANTS gc_template_text TYPE cl_apj_dt_create_content=>ty_text VALUE 'Payment Doc. Status-REFX-OB-I0013' ##NO_TEXT.
    CONSTANTS gc_transport_request TYPE cl_apj_dt_create_content=>ty_transport_request VALUE 'DS4K901986' ##NO_TEXT.
    CONSTANTS gc_package TYPE cl_apj_dt_create_content=>ty_package VALUE 'ZATG_R1_RTR_INT_COLLECTION_T1' ##NO_TEXT.
    CONSTANTS gc_catalog_creation_suecess TYPE zchar200 VALUE 'Job catalog entry created successfully' ##NO_TEXT.
    CONSTANTS gc_catalog_creation_fail TYPE zchar200 VALUE 'Creation of job catalog entry failed:' ##NO_TEXT.
    CONSTANTS gc_template_creation_suecess TYPE zchar200 VALUE 'Job template created successfully' ##NO_TEXT.
    CONSTANTS gc_template_creation_fail TYPE zchar200 VALUE 'Creation of job template failed:' ##NO_TEXT.
    CONSTANTS gc_insert TYPE zchar1 VALUE 'I' ##NO_TEXT.
    CONSTANTS gc_i0007_trans TYPE string VALUE 'MCAK' ##NO_TEXT.
    CONSTANTS gc_i0007_bpl TYPE string VALUE 'BPL_TMOA' ##NO_TEXT.
    CONSTANTS gc_i0007_relevanteval TYPE string VALUE 'ZON' ##NO_TEXT.
    CONSTANTS gc_i0007_action_code TYPE string VALUE 'DISPLAY' ##NO_TEXT.
    CONSTANTS gc_i0007_condition_type TYPE string VALUE 'CONDITION_TYPE' ##NO_TEXT.
    CONSTANTS gc_i0007_ricef_id TYPE string VALUE 'REFX_RE-IB-I0007' ##NO_TEXT.
    CONSTANTS gc_e0012_tcode TYPE sy-tcode VALUE 'FB05' ##NO_TEXT.
    CONSTANTS gc_e0012_payment_type TYPE zchar8 VALUE 'EINGZAHL' ##NO_TEXT.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_atg_refx_constants IMPLEMENTATION.
ENDCLASS.
