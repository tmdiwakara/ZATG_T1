CLASS zcl_atg_ptp_constants DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS gc_ptp_e0023 TYPE zca_enhid VALUE 'PTP-E0023' ##NO_TEXT.
    CONSTANTS gc_goodsreceipt TYPE zca_para_prop_name1 VALUE 'GOODSRECEIPT' ##NO_TEXT.
    CONSTANTS gc_bwart101 TYPE zca_para_prop_name1 VALUE 'BWART101' ##NO_TEXT.
    CONSTANTS gc_bwart301 TYPE zca_para_prop_name1 VALUE 'BWART301' ##NO_TEXT.
    CONSTANTS gc_reasoncode TYPE zca_para_prop_name1 VALUE 'REASON CODE' ##NO_TEXT.
    CONSTANTS gc_supply_sl TYPE zca_para_prop_name1 VALUE 'SUPPLY_SL' ##NO_TEXT.
    CONSTANTS gc_receive_sl TYPE zca_para_prop_name1 VALUE 'RECEIVE_SL' ##NO_TEXT.
    CONSTANTS gc_z001 TYPE ekorg VALUE 'Z001' ##NO_TEXT.
    CONSTANTS gc_z002 TYPE ekorg VALUE 'Z002' ##NO_TEXT.
    CONSTANTS gc_seasn_ss TYPE zde_season VALUE 'SS' ##NO_TEXT.
    CONSTANTS gc_seasn_fw TYPE zde_season VALUE 'FW' ##NO_TEXT.
    CONSTANTS gc_e0007 TYPE zca_enhid VALUE 'PTP-E0007' ##NO_TEXT.
    CONSTANTS gc_flt1 TYPE zca_fltv VALUE 'EKORG' ##NO_TEXT.
    CONSTANTS gc_e TYPE sy-msgty VALUE 'E' ##NO_TEXT.
    CONSTANTS gc_zatg_ptp TYPE sy-msgid VALUE 'ZATG_PTP' ##NO_TEXT.
    CONSTANTS gc_ptp_e007 TYPE zca_param_ricefid VALUE 'PTP-E007' ##NO_TEXT.
    CONSTANTS gc_act_code TYPE zca_actn_code VALUE 'VALIDATION' ##NO_TEXT.
    CONSTANTS gc_cstalk_vbkop TYPE string VALUE '(SAPLV50S)VBPOK_TAB[]' ##NO_TEXT.
    CONSTANTS gc_cstalk_lips TYPE string VALUE '(SAPLV50S)XLIPS[]' ##NO_TEXT.
    CONSTANTS gc_101 TYPE zca_fltv VALUE '101' ##NO_TEXT.
    CONSTANTS gc_301 TYPE zca_fltv VALUE '301' ##NO_TEXT.
    CONSTANTS gc_009 TYPE grund VALUE '009' ##NO_TEXT.
    CONSTANTS gc_en TYPE spras VALUE 'E' ##NO_TEXT.
    CONSTANTS gc_x004 TYPE zca_fltv VALUE 'X004' ##NO_TEXT.
    CONSTANTS gc_emmarae TYPE zca_fltv VALUE 'EMMARAE' ##NO_TEXT.
    CONSTANTS gc_matnr TYPE zca_fltv VALUE 'MATNR' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_act_code TYPE zca_actn_code VALUE 'UPDATE' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_ricef_id TYPE zca_param_ricefid VALUE 'PTP-E0078' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_po_type TYPE zca_para_prop_name1 VALUE 'PO_TYPE' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_acctasscat TYPE zca_para_prop_name1 VALUE 'ACCT_ASSIGN_CATEGORY' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_budget_chk_mc TYPE zca_para_prop_name1 VALUE 'BUDGET_CHK_MSG_CLASS' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_budget_chk_mn TYPE zca_para_prop_name1 VALUE 'BUDGET_CHK_MSG_NUMBER' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_idoctype TYPE zchar30 VALUE 'FSHDLV04' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_mestype TYPE zchar30 VALUE 'DESADV' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_cimtyp TYPE zchar30 VALUE 'ZFSHDLV4' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_port TYPE zchar2 VALUE 'LS' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_vhilm TYPE zchar18 VALUE 'TC_CARTON' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_vhart TYPE zchar4 VALUE 'VERP' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_veltp TYPE zchar1 VALUE 'C' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_exida TYPE zchar1 VALUE 'H' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_velin TYPE zchar1 VALUE '1' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_create_mode TYPE trtyp VALUE 'H' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_change_mode TYPE trtyp VALUE 'V' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_insert_mode TYPE updkz_d VALUE 'I' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_update_mode TYPE updkz_d VALUE 'U' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_itm_upd_pg TYPE string VALUE '(SAPLMEPO)POT[]' ##NO_TEXT.
    CONSTANTS gc_ptp_e0007_ekorg_z001 TYPE zchar4 VALUE 'Z001' ##NO_TEXT.
    CONSTANTS gc_ptp_e0007_ekorg_z002 TYPE zchar4 VALUE 'Z002' ##NO_TEXT.
    CONSTANTS gc_ptp_e0007_waers_aed TYPE zchar4 VALUE 'AED' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_ricef_id TYPE zca_param_ricefid VALUE 'PTP-W0003' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_wbs_element TYPE string VALUE 'WBS_ELEMENT' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_agent_type TYPE string VALUE 'AGENT_TYPE' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_wbselementhierlvl TYPE ps_stufe VALUE '1' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_workflowscenario TYPE zca_para_prop_name1 VALUE 'WORKFLOWSCENARIO' ##NO_TEXT.
    CONSTANTS gc_ptp_e0007_fixd_ex_rate TYPE i VALUE 14 ##NO_TEXT.
    CONSTANTS gc_ptp_e0007_fixd_ex_rate_cb TYPE i VALUE 307 ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_tcode_me21n TYPE tcode VALUE 'ME21N' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_tcode_me22n TYPE tcode VALUE 'ME22N' ##NO_TEXT.
    CONSTANTS gc_w TYPE sy-msgty VALUE 'W' ##NO_TEXT.
    CONSTANTS gc_ptp_e0078_tcode_me23n TYPE tcode VALUE 'ME23N' ##NO_TEXT.
    CONSTANTS gc_zmrk TYPE kschl VALUE 'ZMRK' ##NO_TEXT.
    CONSTANTS gc_po_type TYPE bsart VALUE 'ZNB' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_agent_type_pm TYPE string VALUE 'AGENT_TYPE_PM' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_acc_assgn_cat TYPE string VALUE 'ACC_ASSIGN_CAT' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_purch_org TYPE string VALUE 'PURCH_ORG' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_purch_grp TYPE string VALUE 'PURCH_GRP' ##NO_TEXT.
    CONSTANTS gc_ptp_w0003_acc_assgn_cat_vh TYPE zchar30 VALUE 'MMPUR_REQ_D_KNTTP' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_ricef TYPE z_i_ca_parameter-ricefid VALUE 'PTP-E0001' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_action TYPE z_i_ca_parameter-actioncode VALUE 'EMAIL' ##NO_TEXT.
    CONSTANTS gc_ptp_e0001_property TYPE z_i_ca_parameter-propname1 VALUE 'SENDER_MAIL' ##NO_TEXT.
    CONSTANTS gc_file_ext TYPE zchar4 VALUE '.csv' ##NO_TEXT.
    CONSTANTS gc_reject TYPE zchar5 VALUE 'REJV_' ##NO_TEXT.
    CONSTANTS gc_error_sub TYPE string VALUE 'SAP Notification - Jimmi choo Interface - Error - ' ##NO_TEXT.
    CONSTANTS gc_email_content TYPE string VALUE '<h1>List of status</h1><p>See the attachment for complete status report.</p>' ##NO_TEXT.
    CONSTANTS gc_content_type_html TYPE zchar128 VALUE 'text/html' ##NO_TEXT.
    CONSTANTS gc_content_type_plain TYPE zchar128 VALUE 'text/plain' ##NO_TEXT.
    CONSTANTS gc_po_for TYPE char7 VALUE 'PO_FOR_' ##NO_TEXT.
    CONSTANTS gc_success_sub TYPE string VALUE 'SAP Notification - Jimmi choo Interface - Success - ' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0005 TYPE zca_enhid VALUE 'PTP_IB_I0005' ##NO_TEXT.
    CONSTANTS gc_actn_code_send TYPE zca_actn_code VALUE 'SEND_EMAIL' ##NO_TEXT.
    CONSTANTS gc_ptp_f0001 TYPE zca_enhid VALUE 'PTP-F0001' ##NO_TEXT.
    CONSTANTS gc_actn_code_recv TYPE zca_actn_code VALUE 'RECEIVE_EMAIL' ##NO_TEXT.
    CONSTANTS gc_created TYPE char7 VALUE 'Created' ##NO_TEXT.
    CONSTANTS gc_header TYPE string VALUE 'Inbound File No,ASN No,SAP PO,Delivery Date,Status,Material,Description,VPN,Location,Quantity,Unit Cost' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_plus TYPE zchar1 VALUE '+' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_minus TYPE zchar1 VALUE '-' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_doccat_7 TYPE zchar4 VALUE '7' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_doccat_r TYPE zchar4 VALUE 'R' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_doccat_h TYPE zchar4 VALUE 'h' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_vgtyp TYPE zchar3 VALUE 'V' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_wbsta TYPE zchar3 VALUE 'B' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_buch TYPE zchar3 VALUE 'N' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_error TYPE zchar1 VALUE 'E' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0006_success TYPE zchar1 VALUE 'S' ##NO_TEXT.
    CONSTANTS:
      gc_ptp_ib_i0006_bwart    TYPE c LENGTH 3 VALUE '101' ##NO_TEXT.
    CONSTANTS:
      gc_ptp_ib_i0006_msgtyp   TYPE c LENGTH 3 VALUE 'AEX' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008 TYPE zca_enhid VALUE 'PTP-IB-I0008' ##NO_TEXT.
    CONSTANTS:
      gc_ptp_ib_i0008_error_file TYPE c LENGTH 40 VALUE 'atg_sfa_sap_error_' ##NO_TEXT.
    CONSTANTS:
      gc_ptp_ib_i0008_dif_file TYPE c LENGTH 40 VALUE 'atg_sfa_sap_diffs_' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008_sub TYPE string VALUE 'Daily RMS and Safe Arrival 3PL stock comparison' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008_email_content1 TYPE string VALUE '<p>Hi All,</p><br><p>Please find the attached details of Daily SAP and Safe Arrival stock discrepancies for  ' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008_email_content2 TYPE string VALUE '<br><p>Thanks & Regards,<br><p>IT</p>' ##NO_TEXT.
    CONSTANTS gc_i0008_email_no_file1 TYPE string VALUE '<p>Hi All,</p><br><p>Safe Arrival stock for'.
    CONSTANTS gc_i0008_email_no_file2 TYPE string VALUE 'is not yet received to SAP as at'.
    CONSTANTS gc_ptp_ib_i0008_email_id TYPE zca_param_prpv1 VALUE 'EMAILID' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008_ricef_id TYPE zca_param_ricefid VALUE 'PTP-IB-I0008' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008_dif_header TYPE char256 VALUE 'Material,Plant,SAP Available Stock,SAP Trouble Stock,SFA Available Stock,SFA Trouble Stock,Capture Date,Comments' ##NO_TEXT.
    CONSTANTS gc_ptp_ib_i0008_error_header TYPE char256 VALUE 'Material,Plant,Stock On Hand,In Allocation,In Picking,Non Sellable,Capture Date,Error Reason' ##NO_TEXT.
    CONSTANTS gc_success_email_con_tbl_hdr1 TYPE string VALUE '<table border="1"><tr><th>Purchase order</th><th>Order type</th><th>Purchase Org</th><th>Company Code</th><th>Plant</th>' ##NO_TEXT.
    CONSTANTS gc_success_email_con_tbl_hdr2 TYPE string VALUE '<th>ASN</th><th>No of Materials</th><th>Total Quantity</th></tr>' ##NO_TEXT.
    CONSTANTS gc_error_email_con_tbl_hdr TYPE string VALUE '<table border="1"><tr><th>ASN No</th><th>No of Materials</th></tr>' ##NO_TEXT.
    CONSTANTS gc_success_email_content1 TYPE string VALUE 'Dear Sir, <br> <br>Please find the subject ASN file processed successfully <br> <br>' ##NO_TEXT.
    CONSTANTS gc_success_email_content2 TYPE string VALUE 'See the attachment for the details. <br>' ##NO_TEXT.
    CONSTANTS gc_success_email_content3 TYPE string VALUE 'Please click <a href = "' ##NO_TEXT.
    CONSTANTS gc_success_email_content4 TYPE string VALUE '"><b> Link </b> </a> to login. <br> <br>' ##NO_TEXT.
    CONSTANTS gc_success_email_content5 TYPE string VALUE 'This is an automatically generated email, please do not reply. For further clarifications please contact ITServiceDesk' ##NO_TEXT.
    CONSTANTS gc_success_email_content6 TYPE string VALUE '(<a href="mailto:' ##NO_TEXT.
    CONSTANTS gc_success_email_content7 TYPE string VALUE '"><b>' ##NO_TEXT.
    CONSTANTS gc_success_email_content8 TYPE string VALUE '</b></a>).' ##NO_TEXT.
    CONSTANTS gc_success_email_content1_e TYPE string VALUE 'Dear Sir, <br> <br>Please find the subject ASN file processed with error <br> <br>' ##NO_TEXT.
    CONSTANTS gc_open_tr TYPE string VALUE '<tr>' ##NO_TEXT.
    CONSTANTS gc_close_tr TYPE string VALUE '</tr>' ##NO_TEXT.
    CONSTANTS gc_open_td TYPE string VALUE '<td>' ##NO_TEXT.
    CONSTANTS gc_close_td TYPE string VALUE '</td>' ##NO_TEXT.
    CONSTANTS gc_br TYPE string VALUE '<br>' ##NO_TEXT.
    CONSTANTS gc_actn_code_ser_dsk TYPE zca_actn_code VALUE 'SERVICE_DESK' ##NO_TEXT.
    CONSTANTS gc_edh TYPE string VALUE 'EDH' ##NO_TEXT.
    CONSTANTS gc_asn TYPE string VALUE 'ASN_NO' ##NO_TEXT.
    CONSTANTS gc_no_of_mat TYPE string VALUE 'NO_OF_MAT' ##NO_TEXT.
    CONSTANTS gc_table TYPE string VALUE '</table>' ##NO_TEXT.
    CONSTANTS gc_po TYPE string VALUE 'PO_NO' ##NO_TEXT.
    CONSTANTS gc_po_typ TYPE string VALUE 'PO_TYP' ##NO_TEXT.
    CONSTANTS gc_pur_grp TYPE string VALUE 'PUR_ORG' ##NO_TEXT.
    CONSTANTS gc_comp TYPE string VALUE 'COMPANY' ##NO_TEXT.
    CONSTANTS gc_plant TYPE string VALUE 'PLANT' ##NO_TEXT.
    CONSTANTS gc_tot_qty TYPE string VALUE 'TOT_QTY' ##NO_TEXT.
    CONSTANTS gc_ptp_ob_i0024 TYPE zca_param_ricefid VALUE 'PTP-OB-I0024' ##NO_TEXT.
    CONSTANTS gc_bwart TYPE string VALUE 'BWART' ##NO_TEXT.
    CONSTANTS gc_sobkz TYPE string VALUE 'SOBKZ' ##NO_TEXT.
    CONSTANTS gc_mtart TYPE string VALUE 'MTART' ##NO_TEXT.
    CONSTANTS gc_lfart TYPE string VALUE 'LFART' ##NO_TEXT.
    CONSTANTS gc_stown_plt TYPE string VALUE 'ZZ1_STOWN_PLT' ##NO_TEXT.
    CONSTANTS gc_ptp_e0002 TYPE zca_param_ricefid VALUE 'PTP-E0002' ##NO_TEXT.
    CONSTANTS gc_ptp_e0080_1 TYPE zca_enhid VALUE 'PTP-E0080-1' ##NO_TEXT.
    CONSTANTS gc_ptp_e0080 TYPE zca_enhid VALUE 'PTP-E0080' ##NO_TEXT.
    CONSTANTS gc_ptp_e0080_custimp TYPE zca_enhid VALUE 'PTP-E0080-CUSTIMP' ##NO_TEXT.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_atg_ptp_constants IMPLEMENTATION.
ENDCLASS.
