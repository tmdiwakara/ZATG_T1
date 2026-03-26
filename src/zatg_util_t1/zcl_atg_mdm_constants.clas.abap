CLASS zcl_atg_mdm_constants DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS gc_mda_msgid TYPE symsgid VALUE 'ZATG_MDM' ##NO_TEXT.
    "I0061
    CONSTANTS gc_i0061_wricef TYPE zwricef_name VALUE 'MDA-OB-I0061' ##NO_TEXT.
    CONSTANTS gc_i0061_data_object TYPE zdata_object VALUE 'HTS_CODE' ##NO_TEXT.
    CONSTANTS gc_i0061_event_type TYPE zevent_type VALUE 'JOB' ##NO_TEXT.
    CONSTANTS gc_i0061_log_object TYPE cl_bali_header_setter=>ty_object VALUE 'ZMDALOG' ##NO_TEXT.
    CONSTANTS gc_i0061_logical_port TYPE prx_logical_port_name VALUE 'CPI_OUT' ##NO_TEXT.
    CONSTANTS gc_i0061_sub_object TYPE cl_bali_header_setter=>ty_subobject VALUE 'ZMDASUBOBJECT' ##NO_TEXT.
    CONSTANTS gc_i0061_s_message TYPE string VALUE 'PASS' ##NO_TEXT.
    CONSTANTS gc_i0061_f_message TYPE string VALUE 'FAIL' ##NO_TEXT.
    CONSTANTS gc_i0061_timezone TYPE string VALUE 'UTC' ##NO_TEXT.
    CONSTANTS gc_i0061_proccode_htscode TYPE string VALUE 'HTS_CODE' ##NO_TEXT.
    CONSTANTS gc_i0061_cpi_success_200 TYPE i VALUE 200 ##NO_TEXT.
    CONSTANTS gc_i0061_p_date TYPE string VALUE 'P_DATE' ##NO_TEXT.
    CONSTANTS gc_i0061_p_time TYPE string VALUE 'P_TIME' ##NO_TEXT.
    CONSTANTS gc_i0061_p_chkb TYPE string VALUE 'P_CHKB' ##NO_TEXT.
    CONSTANTS gc_i0061_p_date_text TYPE string VALUE 'Last Sync Date' ##NO_TEXT.
    CONSTANTS gc_i0061_p_time_text TYPE string VALUE 'Last Sync Time' ##NO_TEXT.
    CONSTANTS gc_i0061_p_chkb_text TYPE string VALUE 'Use Above Date/Time For Last Sync Time' ##NO_TEXT.
    CONSTANTS:
          "I0044
      gc_i0044_changetype_add TYPE c LENGTH 3 VALUE 'ADD' ##NO_TEXT.
    CONSTANTS:
      gc_i0044_changetype_upd TYPE c LENGTH 3 VALUE 'UPD' ##NO_TEXT.
    CONSTANTS gc_i0044_messageclass TYPE symsgid VALUE 'ZATG_MDM' ##NO_TEXT.
    CONSTANTS:
      BEGIN OF gc_i0044_create_success,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '016',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-success,
      END OF gc_i0044_create_success .
    CONSTANTS:
      BEGIN OF gc_i0044_update_success,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '017',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-success,
      END OF gc_i0044_update_success .
    CONSTANTS:
      BEGIN OF gc_i0044_entry_exists,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '013',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-error,
      END OF gc_i0044_entry_exists .
    CONSTANTS:
      BEGIN OF gc_i0044_entry_notfound,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '014',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-error,
      END OF gc_i0044_entry_notfound .
    CONSTANTS:
      BEGIN OF gc_i0044_changetype_invalid,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '018',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-error,
      END OF gc_i0044_changetype_invalid .
    CONSTANTS:
      BEGIN OF gc_i0044_error_occured,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '015',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-error,
      END OF gc_i0044_error_occured .
    CONSTANTS:
      BEGIN OF gc_i0044_attr_code_missing,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '019',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-success,
      END OF gc_i0044_attr_code_missing .
    CONSTANTS:
      BEGIN OF gc_i0044_attr_desc_missing,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '020',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-success,
      END OF gc_i0044_attr_desc_missing .
    CONSTANTS:
      BEGIN OF gc_i0044_attr_type_missing,
        msgid    TYPE symsgid VALUE 'ZATG_MDM',
        msgno    TYPE symsgno VALUE '021',
        severity TYPE if_abap_behv_message=>t_severity VALUE if_abap_behv_message=>severity-success,
      END OF gc_i0044_attr_type_missing .
    CONSTANTS:
      gc_i0044_action_ins TYPE c LENGTH 4 VALUE 'INS' ##NO_TEXT.
    CONSTANTS:
      gc_i0044_action_upd TYPE c LENGTH 4 VALUE 'UPD' ##NO_TEXT.
    CONSTANTS:
      gc_i0044_status_200 TYPE c LENGTH 3 VALUE '200' ##NO_TEXT.
    CONSTANTS:
      gc_i0044_status_400 TYPE c LENGTH 3 VALUE '400' ##NO_TEXT.
    "MDA-IB-I0043
    CONSTANTS gc_i0043_wricef TYPE z_i_ca_parameter-ricefid VALUE 'MDA-IB-I0043' ##NO_TEXT.
    CONSTANTS:
      BEGIN OF gc_i0043_action,
        optional     TYPE z_i_ca_parameter-actioncode VALUE 'OPTIONAL',
        email        TYPE z_i_ca_parameter-actioncode VALUE 'EMAIL',
        hireemployee TYPE z_i_ca_parameter-actioncode VALUE 'HIRE_EMPLOYEE',
      END OF gc_i0043_action .
    CONSTANTS:
      BEGIN OF gc_i0043_property,
        fieldname        TYPE z_i_ca_parameter-propname1 VALUE 'FIELDNAME',
        senderemail      TYPE z_i_ca_parameter-propname1 VALUE 'SENDER_EMAIL',
        distributionlist TYPE z_i_ca_parameter-propname1 VALUE 'DISTRIBUTION_LIST',
        cutoffdate       TYPE z_i_ca_parameter-propname1 VALUE 'CUTOFF_DATE',
        dateofbirth      TYPE z_i_ca_parameter-propname2 VALUE 'DATE_OF_BIRTH',
      END OF gc_i0043_property .
    "MDA-IB-I0040
    CONSTANTS gc_i0040_wricef TYPE z_i_ca_parameter-ricefid VALUE 'MDA-IB-I0040' ##NO_TEXT.
    CONSTANTS:
      BEGIN OF gc_i0040_action,
        email TYPE z_i_ca_parameter-actioncode VALUE 'EMAIL',
      END OF gc_i0040_action .
    CONSTANTS:
      BEGIN OF gc_i0040_property,
        fieldname        TYPE z_i_ca_parameter-propname1 VALUE 'FIELDNAME',
        senderemail      TYPE z_i_ca_parameter-propname1 VALUE 'SENDER_EMAIL',
        distributionlist TYPE z_i_ca_parameter-propname1 VALUE 'DISTRIBUTION_LIST',
      END OF gc_i0040_property .
    "MDA-IB-I0007
    CONSTANTS gc_mda_i0007 TYPE z_i_ca_parameter-ricefid VALUE 'MDA-IB-I0007' ##NO_TEXT.
    CONSTANTS:
      BEGIN OF gc_mda_i0007_action,
        display          TYPE z_i_ca_parameter-actioncode VALUE 'DISPLAY',
        acknowledgement  TYPE z_i_ca_parameter-actioncode VALUE 'ACKNOWLEDGEMENT',
        validation_idnum TYPE z_i_ca_parameter-actioncode VALUE 'VALIDATION_IDNUM',
      END OF gc_mda_i0007_action .
    CONSTANTS:
      BEGIN OF gc_mda_i0007_property,
        factorpayee_idtype     TYPE z_i_ca_parameter-propname1 VALUE 'FACTORPAYEEIDTYPE',
        bp_idtype              TYPE z_i_ca_parameter-propname1 VALUE 'BPIDTYPE',
        purchasing_org         TYPE z_i_ca_parameter-propname1 VALUE 'PURCHASEORG',
        contactperson_dept     TYPE z_i_ca_parameter-propname1 VALUE 'CONTACTPERSONDEPT',
        crtype_create          TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_CREATE',
        crtype_change          TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_CHANGE',
        crtype_block           TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_BLOCK',
        crtype_delete          TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_DELETE',
        bp_group               TYPE z_i_ca_parameter-propname1 VALUE 'BPGROUP',
        bp_idtype_refid        TYPE z_i_ca_parameter-propname1 VALUE 'BP_IDTYPE_REFID',
        business_system        TYPE z_i_ca_parameter-propname1 VALUE 'BUSINESS_SYSTEM',
        wf_serv_dyn_agent      TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DYN_AGENT',
        wf_serv_ds_submission  TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_SUBMISSION',
        wf_serv_dept1_approval TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DEP1_APPROVAL',
        wf_serv_dept2_approval TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DEP2_APPROVAL',
        wf_serv_final_approval TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_FIN_APPROVAL',
        wf_serv_reject         TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_REJECT',
        wf_serv_withdraw       TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_WITHDRAW',
        wf_serv_deny           TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DENY',
        wf_serv_acknowledge    TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_ACKNOWLEDGE',
      END OF gc_mda_i0007_property .
    CONSTANTS:
      BEGIN OF gc_mda_i0007_enh,
        e001 TYPE zca_enhid VALUE 'MDA-IB-I0007-001',
        e002 TYPE zca_enhid VALUE 'MDA-IB-I0007-002',
        e003 TYPE zca_enhid VALUE 'MDA-IB-I0007-003',
        e004 TYPE zca_enhid VALUE 'MDA-IB-I0007-004',
        e005 TYPE zca_enhid VALUE 'MDA-IB-I0007-005',
        e006 TYPE zca_enhid VALUE 'MDA-IB-I0007-006',
        e007 TYPE zca_enhid VALUE 'MDA-IB-I0007-007',
        e008 TYPE zca_enhid VALUE 'MDA-IB-I0007-008',
        e009 TYPE zca_enhid VALUE 'MDA-IB-I0007-009',
        e010 TYPE zca_enhid VALUE 'MDA-IB-I0007-010',
        e011 TYPE zca_enhid VALUE 'MDA-IB-I0007-011',
      END OF gc_mda_i0007_enh .
    CONSTANTS:
      BEGIN OF gc_mda_i0007_enh_filter,
        cr_type         TYPE z_i_enh_detail-flt1 VALUE 'CR_TYPE',
        wf_service_name TYPE z_i_enh_detail-flt1 VALUE 'WF_SERVICE_NAME',
        business_system TYPE z_i_enh_detail-flt1 VALUE 'BUSINESS_SYSTEM',
      END OF gc_mda_i0007_enh_filter .

    "ARB-OB-I0001
    CONSTANTS gc_arb_i0001 TYPE zca_enhid VALUE 'ARB-OB-I0001' ##NO_TEXT.
    CONSTANTS:
      BEGIN OF gc_arb_i0001_enh_filter,
        wf_service_name TYPE z_i_enh_detail-flt1 VALUE 'WF_SERVICE_NAME',
        cr_type         TYPE z_i_enh_detail-flt1 VALUE 'CR_TYPE',
        business_system TYPE z_i_enh_detail-flt1 VALUE 'BUSINESS_SYSTEM', "+DS4K904385
      END OF gc_arb_i0001_enh_filter .
    CONSTANTS:
      BEGIN OF gc_arb_i0001_enh,
        e001 TYPE zca_enhid VALUE 'ARB-OB-I0001-001',
        e002 TYPE zca_enhid VALUE 'ARB-OB-I0001-002',
        e003 TYPE zca_enhid VALUE 'ARB-OB-I0001-003',
        e004 TYPE zca_enhid VALUE 'ARB-OB-I0001-004',
        e005 TYPE zca_enhid VALUE 'ARB-OB-I0001-005',
        e006 TYPE zca_enhid VALUE 'ARB-OB-I0001-006',
        e007 TYPE zca_enhid VALUE 'ARB-OB-I0001-007', "+DS4K904475
        e008 TYPE zca_enhid VALUE 'ARB-OB-I0001-008', "+DS4K904479
        e009 TYPE zca_enhid VALUE 'ARB-OB-I0001-009', "+DS4K905620
        e010 TYPE zca_enhid VALUE 'ARB-OB-I0001-010', "+DS4K905766
        e011 TYPE zca_enhid VALUE 'ARB-OB-I0001-011', "+DS4K905766
        e012 TYPE zca_enhid VALUE 'ARB-OB-I0001-012', "+DS4K905766
        e013 TYPE zca_enhid VALUE 'ARB-OB-I0001-013', "+DS4K906198
        e014 TYPE zca_enhid VALUE 'ARB-OB-I0001-014', "+DS4K906470
        e015 TYPE zca_enhid VALUE 'ARB-OB-I0001-015', "+DS4K905772
      END OF gc_arb_i0001_enh .
    CONSTANTS:
      BEGIN OF gc_arb_i0001_action,
        display           TYPE z_i_ca_parameter-actioncode VALUE 'DISPLAY',
        acknowledgement   TYPE z_i_ca_parameter-actioncode VALUE 'ACKNOWLEDGEMENT',
        validation_idnum  TYPE z_i_ca_parameter-actioncode VALUE 'VALIDATION_IDNUM', "+DS4K905620
        sender_email      TYPE z_i_ca_parameter-actioncode VALUE 'SENDER_EMAIL',
        sender_email_name TYPE z_i_ca_parameter-actioncode VALUE 'SENDER_EMAIL_NAME',
      END OF gc_arb_i0001_action .
    CONSTANTS:
      BEGIN OF gc_arb_i0001_property,
        business_system        TYPE z_i_ca_parameter-propname1 VALUE 'BUSINESS_SYSTEM',
        wf_serv_dyn_agent      TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DYN_AGENT',
        wf_serv_ds_submission  TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_SUBMISSION',
        wf_serv_dept1_approval TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DEP1_APPROVAL',
        wf_serv_dept2_approval TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DEP2_APPROVAL',
        wf_serv_final_approval TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_FIN_APPROVAL',
        wf_serv_reject         TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_REJECT',
        wf_serv_withdraw       TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_WITHDRAW',
        wf_serv_deny           TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_DENY',
        wf_serv_acknowledge    TYPE z_i_ca_parameter-propname1 VALUE 'SERVICE_NAME_ACKNOWLEDGE',
        cr_type                TYPE z_i_ca_parameter-propname1 VALUE 'CHANGEREQUESTTYPE',
        bp_idtype_smid         TYPE z_i_ca_parameter-propname1 VALUE 'BP_IDTYPE_SMID',
        bp_idtype_ref_uuid     TYPE z_i_ca_parameter-propname1 VALUE 'BP_IDTYPE_REF_UUID',
        sender_email           TYPE z_i_ca_parameter-propname1 VALUE 'SENDER_EMAIL',
        wf_reject_step         TYPE z_i_ca_parameter-propname1 VALUE 'WF_REJECT_STEP',
        crtype_create          TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_CREATE',
        crtype_change          TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_CHANGE',
        crtype_block           TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_BLOCK',
        crtype_delete          TYPE z_i_ca_parameter-propname1 VALUE 'CRTYPE_DELETE',
        bp_idtype              TYPE z_i_ca_parameter-propname1 VALUE 'BP_IDTYPE', "+DS4K905620
      END OF gc_arb_i0001_property .

    "Ariba generic fields are case-sensitive
    CONSTANTS:
      BEGIN OF gc_arb_i0001_gen_custom_fld,
        factorpayee              TYPE c LENGTH 30 VALUE 'FactorPayee',
*        factorpayee_bankaccount  TYPE c LENGTH 30 VALUE 'fpBankAccount', "-DS4K907537
        is_factorpayee           TYPE c LENGTH 30 VALUE 'ZZ1_isFactorPayee',

        "---Begin of +DS4K907537---
        fp_name                  TYPE c LENGTH 30 VALUE 'FactorPayee',
        fp_bankaccount           TYPE c LENGTH 30 VALUE 'FP.accountNumber',
        fp_bankacc_externalid    TYPE c LENGTH 30 VALUE 'FP.bankAccountExternalID',
        fp_bankcountry           TYPE c LENGTH 30 VALUE 'FP.country',
        fp_bankkey               TYPE c LENGTH 30 VALUE 'FP.key',
        fp_bankid                TYPE c LENGTH 30 VALUE 'FP.id',
        fp_iban                  TYPE c LENGTH 30 VALUE 'FP.bankAccountStandardID',
        fp_bankacc_holder        TYPE c LENGTH 30 VALUE 'FP.accountName',
        "---End of +DS4K907537---

        supplier_requester_email TYPE c LENGTH 30 VALUE 'SUPPLIERREQUESTEREMAIL', "+DS4K905764

        "---Begin of +DS4K905620---
        finance_cp_name          TYPE c LENGTH 30 VALUE 'financeContact',
        finance_cp_email         TYPE c LENGTH 30 VALUE 'financeEmail',
        finance_cp_phone         TYPE c LENGTH 30 VALUE 'financePhone',
        org_cp_name              TYPE c LENGTH 30 VALUE 'lastName',
        org_cp_email             TYPE c LENGTH 30 VALUE 'contactEmail',
        org_cp_phone             TYPE c LENGTH 30 VALUE 'contactPhone',
        "---End of +DS4K905620---

        "---Begin of +DS4K905766---
        tcc_number               TYPE c LENGTH 30 VALUE 'TCC_NUM',
        tcc_expiry_date          TYPE c LENGTH 30 VALUE 'TCC_EXPRY',
        tcc_start_date           TYPE c LENGTH 30 VALUE 'TCC_START',
        payment_method           TYPE c LENGTH 30 VALUE 'PAYMENT_METHODCODE',
        "---End of +DS4K905766---

        anid                     TYPE c LENGTH 30 VALUE 'ZANID', "+DS4K908615

      END OF gc_arb_i0001_gen_custom_fld .

    "---Begin of +DS4K905766---
    CONSTANTS: BEGIN OF gc_mda_boundary_app,
                 ariba  TYPE c LENGTH 10 VALUE 'ARIBA',
                 ounass TYPE c LENGTH 10 VALUE 'OUNASS',
                 manual TYPE c LENGTH 10 VALUE 'MANUAL', "+DS4K907145
               END OF gc_mda_boundary_app.
    "---End of +DS4K905766---

    CONSTANTS gc_mda_w0001 TYPE zca_enhid VALUE 'MDA-W-0001' ##NO_TEXT. "DS4K904385
    CONSTANTS:
      BEGIN OF gc_mda_w0001_property,
        p_ati TYPE string  VALUE 'P_ATI',
        p_oun TYPE string  VALUE 'P_OUN',
        p_bea TYPE string  VALUE 'P_BEA',
      END OF gc_mda_w0001_property .
    CONSTANTS:
      BEGIN OF gc_mda_w0001_property_text,
        p_ati TYPE string  VALUE 'ATI- Fashion',
        p_oun TYPE string  VALUE 'Ounass- Fashion',
        p_bea TYPE string  VALUE 'Beauty',
      END OF gc_mda_w0001_property_text .
    CONSTANTS:
      BEGIN OF gc_mda_w0001_appl_log,
        logger TYPE cl_bali_header_setter=>ty_object  VALUE 'ZMDALOG',
        sublog TYPE cl_bali_header_setter=>ty_subobject  VALUE 'ZMDASUBOBJECT',
      END OF gc_mda_w0001_appl_log .
    CONSTANTS:
      BEGIN OF gc_mda_w0001_appr_status,
        tobeapproved TYPE c  VALUE ' ',
        approved     TYPE c  VALUE 'A',
        rejected     TYPE c  VALUE 'R',
      END OF gc_mda_w0001_appr_status .
    CONSTANTS:
      BEGIN OF gc_mda_w0001_updt_status,
        tobeupdated TYPE c  VALUE ' ',
        success     TYPE c  VALUE 'S',
        failed      TYPE c  VALUE 'F',
      END OF gc_mda_w0001_updt_status .
    CONSTANTS:
      BEGIN OF gc_mda_w0001_col_headers,
        row_id         TYPE string VALUE 'ROW ID',
        old_material   TYPE string VALUE 'OLD MAT',
        old_season     TYPE string VALUE 'OLD SEASON',
        old_year       TYPE string VALUE 'OLD YEAR',
        old_collection TYPE string VALUE 'OLD COLLECT',
        old_theme      TYPE string VALUE 'OLD THEME',
        new_material   TYPE string VALUE 'NEW MAT',
        new_season     TYPE string VALUE 'NEW SEASON',
        new_year       TYPE string VALUE 'NEW YEAR',
        new_collection TYPE string VALUE 'NEW COLLECT',
        new_theme      TYPE string VALUE 'NEW THEME',
        error_message  TYPE string VALUE 'ERROR MESSAGE',
      END OF gc_mda_w0001_col_headers .
    CONSTANTS:
      BEGIN OF gc_arb_e0001_details,
        ricefw                       TYPE zca_enhid VALUE 'ARB-E0001',
        structure_gl                 TYPE string    VALUE 'BAPI_GL Account',
        valuepart1_gl                TYPE string    VALUE 'GL Account',
        structure_cc                 TYPE string    VALUE 'BAPI_Cost Center',
        valuepart1_cc                TYPE string    VALUE 'Cost Center',
        structure_ac                 TYPE string    VALUE 'BAPI_Account Assignment',
        valuepart1_ac                TYPE string    VALUE 'Account Assignment',
        action                       TYPE zca_actn_code VALUE 'DATA_UPDATE',
        ricefw_contract              TYPE zca_enhid     VALUE 'ARB-E0001-02',
        propname1                    TYPE zca_para_prop_name1 VALUE 'ACCOUNT_ASSIGNMENT',
        propname1_status             TYPE zca_para_prop_name1 VALUE 'PURCHASE_CONTRACT_STATUS',
        ricefw_master                TYPE zca_enhid     VALUE 'ARB-E0001-01',
        action_master                TYPE zca_actn_code VALUE 'MASTERDATA_VALID',
        propname1_itemmaster         TYPE zca_para_prop_name1 VALUE 'ITEM_CATEGORY',
        propname1_matmaster          TYPE zca_para_prop_name2 VALUE 'MATERIAL_TYPE',
        propname1_materialgroup      TYPE zca_para_prop_name1 VALUE 'MATERIAL_GROUP',
        action__cond_attr_defaulting TYPE zca_actn_code     VALUE 'COND_ATTR_DEFAULTING',
        action__item_cat_determination TYPE zca_actn_code     VALUE 'PO_ITEM_FILTER',
        poitem_filter1               TYPE c LENGTH 30 VALUE 'ITEM_CAT',
      END OF gc_arb_e0001_details .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ATG_MDM_CONSTANTS IMPLEMENTATION.
ENDCLASS.
