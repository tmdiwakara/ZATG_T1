CLASS zcl_atg_ppm_constants DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS gc_ppm_w0003_evnt_class_name TYPE zchar30 VALUE 'ZCL_PPM_WF_PAYMENT_CERTIFICATE' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_evnt_name TYPE zchar32 VALUE 'TOBEAPPROVED' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_evnt_para_name_pc TYPE zchar32 VALUE 'IS_PAYMENT_CERTIFICATE' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_para_name_ccode TYPE zchar32 VALUE 'IV_COMPANY_CODE' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_para_name_reqby TYPE zchar32 VALUE 'RequestedBy' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_para_name_supname TYPE zchar32 VALUE 'SupplierName' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_para_name_agent TYPE zchar32 VALUE '_WI_ACTUAL_AGENT' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_para_name_result TYPE zchar32 VALUE '_RESULT' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_para_name_note TYPE zchar32 VALUE 'ACTION_COMMENTS' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_approved_result TYPE zchar4 VALUE '0001' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_rejected_result TYPE zchar4 VALUE '0002' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_processedbyname TYPE zchar32 VALUE 'PROCESSEDBYNAME' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_processedby TYPE zchar32 VALUE 'PROCESSEDBY' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_comments TYPE zchar32 VALUE 'COMMENTS' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_processedon TYPE zchar32 VALUE 'PROCESSEDON' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_apprlvl TYPE zchar32 VALUE 'APPROVALLEVEL' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_url TYPE zchar32 VALUE 'IV_PC_URL' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_project TYPE zchar32 VALUE 'PROJECT' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_usrtyp TYPE zchar2 VALUE 'US' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_data TYPE zchar32 VALUE 'PaymentCertificateData' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_approved TYPE zchar8 VALUE 'APPROVED' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_rejected TYPE zchar8 VALUE 'REJECTED' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_approved_stat TYPE int1 VALUE '3' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_rejected_stat TYPE int1 VALUE '4' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_wf_initiator TYPE zchar32 VALUE '_WF_INITIATOR' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_quantityunit TYPE zchar2 VALUE 'EA' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_no TYPE zchar32 VALUE 'PaymentCertNo' ##NO_TEXT.
    CONSTANTS gc_ppm_w0003_pc_typ_desc TYPE zchar32 VALUE 'PCTypeDesc' ##NO_TEXT.

    CONSTANTS gc_ppm_w0004_documenttype TYPE xblnr VALUE 'BKPFF'.
    CONSTANTS gc_ppm_w0004_bustrantype TYPE glvor VALUE 'RFBU'.
    CONSTANTS gc_ppm_w0004_accdocumenttype TYPE blart VALUE 'SA'.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_atg_ppm_constants IMPLEMENTATION.
ENDCLASS.
