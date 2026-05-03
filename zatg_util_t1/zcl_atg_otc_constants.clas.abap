CLASS zcl_atg_otc_constants DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS gc_entity_deliverydocument TYPE ztarget_entity VALUE 'DELIVERYDOCUMENT' ##NO_TEXT.
    CONSTANTS gc_delivery_service_id TYPE zservice_id VALUE 'Z_UI_PTP_DELIVERYDOCUMENT' ##NO_TEXT.
    CONSTANTS gc_action_name_do TYPE zaction_name VALUE 'AI_0953559ED3A207D5E93447CEA28' ##NO_TEXT.
    CONSTANTS gc_entity_purchaseorder TYPE ztarget_entity VALUE 'PURCHASEORDERS' ##NO_TEXT.
    CONSTANTS gc_purchaseorder_service_id TYPE zservice_id VALUE 'Z_UI_PTP_PURCHASEORDER' ##NO_TEXT.
    CONSTANTS gc_action_name_po TYPE zaction_name VALUE 'AI_9E7EE0E21F9D424F2496DC459B2' ##NO_TEXT.
    CONSTANTS gc_outbounddelivery_service_id TYPE zservice_id VALUE 'Z_UI_OTC_OUTBDELIVERY' ##NO_TEXT.
    CONSTANTS gc_entity_outbdeliveries TYPE ztarget_entity VALUE 'OUTBDELIVERIES' ##NO_TEXT.
    CONSTANTS gc_action_name_pgi TYPE zaction_name VALUE 'AI_C7A5113E824BD07E6E005B43C49' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0008 TYPE zca_enhid VALUE 'OTC-OB-I0008' ##NO_TEXT.
    CONSTANTS gc_otc_xkomv TYPE zca_enhid VALUE '(SAPMV45A)XKOMV[]' ##NO_TEXT.
    CONSTANTS gc_otc_e0011 TYPE zca_enhid VALUE 'OTC-E0011' ##NO_TEXT.
    CONSTANTS gc_otc_e0007 TYPE zca_enhid VALUE 'OTC-E0007' ##NO_TEXT.
    CONSTANTS gc_otc_e0008 TYPE zca_enhid VALUE 'OTC-E0008' ##NO_TEXT.
    CONSTANTS gc_ordertyp TYPE zca_flt VALUE 'ORDER_TYPE' ##NO_TEXT.
    CONSTANTS gc_country TYPE zca_flt VALUE 'COUNTRY' ##NO_TEXT.
    CONSTANTS gc_brand TYPE zca_flt VALUE 'BRAND' ##NO_TEXT.
    CONSTANTS gc_zpur TYPE kschl VALUE 'ZPUR' ##NO_TEXT.
    CONSTANTS gc_001 TYPE zca_enhid VALUE '001' ##NO_TEXT.
    CONSTANTS gc_m TYPE kappl VALUE 'M' ##NO_TEXT.
    CONSTANTS gc_1052 TYPE bukrs VALUE '1052' ##NO_TEXT.
    CONSTANTS gc_zatg_ate_logo TYPE string VALUE 'ZATG_ATE_LOGO' ##NO_TEXT.
    CONSTANTS:
      gc_graphic   TYPE c LENGTH 10 VALUE 'GRAPHICS' ##NO_TEXT.
    CONSTANTS:
      gc_bmap   TYPE c LENGTH 4 VALUE 'BMAP' ##NO_TEXT.
    CONSTANTS:
      gc_bcol   TYPE c LENGTH 4 VALUE 'BCOL' ##NO_TEXT.
    CONSTANTS gc_zqt1 TYPE zca_fltv VALUE 'ZQT1' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_ricef_id TYPE zca_enhid VALUE 'OTC-W0002' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_enh_so_approval TYPE zca_enhid VALUE 'OTC-W0002_001' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_enh_reject_reason TYPE zca_enhid VALUE 'OTC-W0002_002' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_action_code TYPE zca_enhid VALUE 'DISPLAY' ##NO_TEXT.
    CONSTANTS gc_so_item_display TYPE zca_enhid VALUE 'SO_ITEM_DISPLAY' ##NO_TEXT.
    CONSTANTS gc_del_hed_display TYPE zca_enhid VALUE 'DEL_HED_DISPLAY' ##NO_TEXT.
    CONSTANTS gc_so_hed_display TYPE zca_enhid VALUE 'SO_HED_DISPLAY' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_order_type TYPE zca_enhid VALUE 'ORDER_TYPE' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_rejection_reason TYPE abgru_va VALUE 'Z1' ##NO_TEXT.
    CONSTANTS gc_otc_w0002_request_reason TYPE zca_enhid VALUE 'APPROVAL_REQUEST_REASON_ID' ##NO_TEXT.
    CONSTANTS gc_otc_e0007_ricef_id TYPE z_i_ca_parameter-ricefid VALUE 'OTC-ENH-E0007' ##NO_TEXT.
    CONSTANTS gc_otc_e0007_ricef_id1 TYPE z_i_ca_parameter-ricefid VALUE 'OTC-E0007-01' ##NO_TEXT.
    CONSTANTS gc_otc_e0007_ricef_id2 TYPE z_i_ca_parameter-ricefid VALUE 'OTC-E0007-02' ##NO_TEXT.
    CONSTANTS gc_text TYPE z_i_ca_parameter-actioncode VALUE 'TEXT' ##NO_TEXT.
    CONSTANTS gc_validation TYPE z_i_ca_parameter-actioncode VALUE 'VALIDATION' ##NO_TEXT.
    CONSTANTS gc_otc_e0007_action_code TYPE z_i_ca_parameter-actioncode VALUE 'VALIDATION' ##NO_TEXT.
    CONSTANTS gc_otc_e0007_order_type TYPE z_i_ca_parameter-propname1 VALUE 'AUART' ##NO_TEXT.
    CONSTANTS gc_rtl_e0011 TYPE z_i_ca_parameter-ricefid VALUE 'RTL-E0011' ##NO_TEXT.
    CONSTANTS gc_rtl_e0011_variant TYPE z_i_ca_parameter-actioncode VALUE 'VARIANT' ##NO_TEXT.
    CONSTANTS gc_check_auth TYPE zca_enhid VALUE 'CHECK_AUTH' ##NO_TEXT.
    CONSTANTS gc_e TYPE zchar1 VALUE 'E' ##NO_TEXT.
    CONSTANTS gc_change TYPE zchar6 VALUE 'CHANGE' ##NO_TEXT.
    CONSTANTS gc_create TYPE zchar6 VALUE 'CREATE' ##NO_TEXT.
    CONSTANTS gc_otc_ib_0001 TYPE zca_enhid VALUE 'OTC-IB-0001' ##NO_TEXT.
    CONSTANTS gc_otc_ib_0001_order_type TYPE zca_enhid VALUE 'AUART' ##NO_TEXT.
    CONSTANTS gc_tdid TYPE zchar4 VALUE 'TDID' ##NO_TEXT.
    CONSTANTS gc_tdobject TYPE zchar8 VALUE 'TDOBJECT' ##NO_TEXT.
    CONSTANTS gc_otc_e0031_ricef TYPE zca_enhid VALUE 'OTC-E0031' ##NO_TEXT.
    CONSTANTS gc_otc_e0031_action TYPE z_i_ca_parameter-actioncode VALUE 'DELETION' ##NO_TEXT.
    CONSTANTS gc_otc_e0031_property TYPE z_i_ca_parameter-propname1 VALUE 'AGING_DAYS' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0009 TYPE zca_enhid VALUE 'OTC-IB-I0009' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0008 TYPE zca_enhid VALUE 'OTC-IB-I0008' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0009_order_type TYPE zca_enhid VALUE 'AUART' ##NO_TEXT.
    CONSTANTS gc_otc_shiptosrc TYPE zchar2 VALUE 'SH' ##NO_TEXT.
    CONSTANTS gc_otc_shiptos4 TYPE zchar2 VALUE 'WE' ##NO_TEXT.
    CONSTANTS gc_otc_soldtosrc TYPE zchar2 VALUE 'SP' ##NO_TEXT.
    CONSTANTS gc_otc_soldtos4 TYPE zchar2 VALUE 'AG' ##NO_TEXT.
    CONSTANTS gc_otc_paytosrc TYPE zchar2 VALUE 'PY' ##NO_TEXT.
    CONSTANTS gc_otc_paytos4 TYPE zchar2 VALUE 'RG' ##NO_TEXT.
    CONSTANTS gc_otc_updateflag TYPE zchar1 VALUE 'U' ##NO_TEXT.
    CONSTANTS gc_otc_langu TYPE zchar2 VALUE 'EN' ##NO_TEXT.
    CONSTANTS gc_otc_e0010 TYPE zca_enhid VALUE 'OTC-E0010' ##NO_TEXT.
    CONSTANTS gc_otc_e0017 TYPE zca_enhid VALUE 'OTC-E0017' ##NO_TEXT.
    CONSTANTS gc_vendor_parameter TYPE z_i_ca_parameter-propname3 VALUE 'VENDOR_PARAMETER' ##NO_TEXT.
    CONSTANTS gc_source_different TYPE z_i_ca_parameter-propname4 VALUE 'DIFF_SOURCE_LOCATION' ##NO_TEXT.
    CONSTANTS gc_i0022_tt_retdel TYPE zchar20 VALUE 'RETURNDELV' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_ricef TYPE zca_enhid VALUE 'OTC-E0030' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_action TYPE z_i_ca_parameter-actioncode VALUE 'WEEKS' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_property TYPE z_i_ca_parameter-propname1 VALUE 'NUM_OF_WEEKS_SALES' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_prp_thrshld TYPE z_i_ca_parameter-propname1 VALUE 'THRESHOLD_SALES_VAL' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_act_thrshld TYPE z_i_ca_parameter-actioncode VALUE 'SALES_PCT' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_act_goodsmvmt TYPE z_i_ca_parameter-actioncode VALUE 'GOODS_MVMT' ##NO_TEXT.
    CONSTANTS gc_otc_e0030_prp_goodsmvmt TYPE z_i_ca_parameter-propname1 VALUE 'GOODS_MVMT_TYP' ##NO_TEXT.
    CONSTANTS gc_otc_xvbap TYPE zca_enhid VALUE '(SAPMV45A)XVBAP[]' ##NO_TEXT.
    CONSTANTS gc_otc_yvbap TYPE zca_enhid VALUE '(SAPMV45A)YVBAP[]' ##NO_TEXT.
    CONSTANTS gc_otc_textid_zh09 TYPE zchar4 VALUE 'ZH09' ##NO_TEXT.
    CONSTANTS gc_otc_textid_zh10 TYPE zchar4 VALUE 'ZH10' ##NO_TEXT.
    CONSTANTS gc_otc_textid_zh11 TYPE zchar4 VALUE 'ZH11' ##NO_TEXT.
    CONSTANTS gc_otc_textid_zh12 TYPE zchar4 VALUE 'ZH12' ##NO_TEXT.
    CONSTANTS gc_otc_partfn_zf TYPE zchar2 VALUE 'ZF' ##NO_TEXT.
    CONSTANTS gc_otc_partfn_zr TYPE zchar2 VALUE 'ZR' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0003 TYPE zca_enhid VALUE 'OTC-IB-I0003' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0003_action TYPE z_i_ca_parameter-actioncode VALUE 'VALIDATION' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0003_fpf TYPE zca_enhid VALUE 'FORWARD_PF' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0003_rpf TYPE zca_enhid VALUE 'RETURN_PF' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0003_st TYPE zca_enhid VALUE 'SHIPPING_TYPE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_exauth TYPE zotc_doc_st_status VALUE 'EXAUTH' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_process TYPE zotc_doc_st_status VALUE 'PROCESSING' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_retauth TYPE zotc_doc_st_status VALUE 'RETAUTH' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_retaccept TYPE zotc_doc_st_status VALUE 'RETACCEPT' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_exsrcfail TYPE zotc_doc_st_status VALUE 'EXSRCFAIL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_srcfail TYPE zotc_doc_st_status VALUE 'SRCFAIL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_retcancel TYPE zotc_doc_st_status VALUE 'RETCANCEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_ordcancel TYPE zotc_doc_st_status VALUE 'ORDCANCEL' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_ordertype TYPE zotc_doc_st_param VALUE 'AUART' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_rejreason TYPE zotc_doc_st_param VALUE 'ABGRU' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_potype TYPE zotc_doc_st_param VALUE 'BSARK' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_deltype TYPE zotc_doc_st_param VALUE 'LFART' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_billtype TYPE zotc_doc_st_param VALUE 'FKART' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_condtype TYPE zotc_doc_st_param VALUE 'KSCHL' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_shp_event TYPE zotc_doc_st_param VALUE 'EVENT_CODE' ##NO_TEXT.
    CONSTANTS gc_mult_stat_para_shp_delty TYPE zotc_doc_st_param VALUE 'DELIVERY_TYPE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007 TYPE zca_enhid VALUE 'OTC-OB-I0007' ##NO_TEXT.
    CONSTANTS gc_otc_head_dt TYPE zchar40 VALUE '(SAPLRFM_ST_STOCKADJUSTMENT)LS_DATA' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_distrbtd TYPE zotc_doc_st_status VALUE 'DISTRIBUTE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_rdyfrcol TYPE zotc_doc_st_status VALUE 'RDYFORCOLL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_delstart TYPE zotc_doc_st_status VALUE 'DELSTARTED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_shipfail TYPE zotc_doc_st_status VALUE 'SHIPFAIL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_retfail TYPE zotc_doc_st_status VALUE 'RETFAIL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_retcoll TYPE zotc_doc_st_status VALUE 'RETITMCOLL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_disptchd TYPE zotc_doc_st_status VALUE 'DISPATCHED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_itemscol TYPE zotc_doc_st_status VALUE 'ITEMSCOLL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_shipdel TYPE zotc_doc_st_status VALUE 'SHIPDEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_invrdy TYPE zotc_doc_st_status VALUE 'INVREADY' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_ccrdntrdy TYPE zotc_doc_st_status VALUE 'CANCRDNTREADY' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_rcrdntrdy TYPE zotc_doc_st_status VALUE 'RMACRDNTREADY' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_canc_stat_new TYPE zotc_ecom_canc_stat VALUE 'NEW' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_canc_stat_pending TYPE zotc_ecom_canc_stat VALUE 'PENDING' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_canc_stat_succ TYPE zotc_ecom_canc_stat VALUE 'SUCCESS' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_canc_stat_err TYPE zotc_ecom_canc_stat VALUE 'ERROR' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_stat_retrefund TYPE zotc_doc_st_status VALUE 'RETREFUND' ##NO_TEXT.
    CONSTANTS gc_fareye_deltype_forward TYPE zdeltype VALUE 'FORWARD' ##NO_TEXT.
    CONSTANTS gc_fareye_deltype_return TYPE zdeltype VALUE 'RETURN' ##NO_TEXT.
    CONSTANTS gc_fareye_event_ofd TYPE zeventcode VALUE 'OFD' ##NO_TEXT.
    CONSTANTS gc_fareye_event_drs TYPE zeventcode VALUE 'DRS' ##NO_TEXT.
    CONSTANTS gc_fareye_event_paf TYPE zeventcode VALUE 'PAF' ##NO_TEXT.
    CONSTANTS gc_fareye_event_shp TYPE zeventcode VALUE 'SHP' ##NO_TEXT.
    CONSTANTS gc_fareye_event_nxd TYPE zeventcode VALUE 'NXD' ##NO_TEXT.
    CONSTANTS gc_fareye_event_del TYPE zeventcode VALUE 'DEL' ##NO_TEXT.
    CONSTANTS gc_fareye_event_shc  TYPE zeventcode VALUE 'SHC ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_crc  TYPE zeventcode VALUE 'CRC ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_pdl  TYPE zeventcode VALUE 'PDL ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_hcs  TYPE zeventcode VALUE 'HCS ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_rtc  TYPE zeventcode VALUE 'RTC ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_ucl  TYPE zeventcode VALUE 'UCL ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_ohb  TYPE zeventcode VALUE 'OHB ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_hdc  TYPE zeventcode VALUE 'HDC ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_rto  TYPE zeventcode VALUE 'RTO ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_onh  TYPE zeventcode VALUE 'ONH ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_shd  TYPE zeventcode VALUE 'SHD ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_int  TYPE zeventcode VALUE 'INT ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_des  TYPE zeventcode VALUE 'DES ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_ofp  TYPE zeventcode VALUE 'OFP ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_hub  TYPE zeventcode VALUE 'HUB ' ##NO_TEXT.
    CONSTANTS gc_fareye_event_cld  TYPE zeventcode VALUE 'CLD ' ##NO_TEXT.
    CONSTANTS gc_otc_vbtyp_forward TYPE vbtypl VALUE 'J' ##NO_TEXT.
    CONSTANTS gc_otc_vbtyp_return TYPE vbtypl VALUE 'T' ##NO_TEXT.
    CONSTANTS gc_i0022_tt_frddel TYPE zchar20 VALUE 'FORWARDDELV' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_preord TYPE zotc_doc_st_status VALUE 'PREORDER' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_srcfail TYPE zotc_doc_st_status VALUE 'SRCFAIL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_process TYPE zotc_doc_st_status VALUE 'PROCESSING' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_invready TYPE zotc_doc_st_status VALUE 'INVREADY' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_cancel TYPE zotc_doc_st_status VALUE 'CANCEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_codcancel TYPE zotc_doc_st_status VALUE 'CODCANCEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_ccrdntrdy TYPE zotc_doc_st_status VALUE 'CANCRDNTREADY' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_distrbtd TYPE zotc_doc_st_status VALUE 'DISTRIBUTE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_shpmanif TYPE zotc_doc_st_status VALUE 'SHPMANIFEST' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_shpdispch TYPE zotc_doc_st_status VALUE 'SHPDISPATCHED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_rmaauth TYPE zotc_doc_st_status VALUE 'RMAAUTH' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_rmaapprv TYPE zotc_doc_st_status VALUE 'RMAAPPROVED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_retcomplt TYPE zotc_doc_st_status VALUE 'RETCOMPLETED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_closed TYPE zotc_doc_st_status VALUE 'CLOSED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_rcrdntrdy TYPE zotc_doc_st_status VALUE 'RMACRDNTREADY' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_outfordel TYPE zotc_doc_st_status VALUE 'OUTFORDEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_nxtfordel TYPE zotc_doc_st_status VALUE 'NXTFORDEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_reschld TYPE zotc_doc_st_status VALUE 'RESCHEDULED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_delivrd TYPE zotc_doc_st_status VALUE 'DELIVERED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_pickdup TYPE zotc_doc_st_status VALUE 'SHPPICKEDUP' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_shpcrtd TYPE zotc_doc_st_status VALUE 'SHPCREATED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_custrls TYPE zotc_doc_st_status VALUE 'CUSTRELEASED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_partdel TYPE zotc_doc_st_status VALUE 'PARTDELIVERED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_heldcus TYPE zotc_doc_st_status VALUE 'HELDINCUST' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_rtocanc TYPE zotc_doc_st_status VALUE 'RTOCANCELLED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_undrclr TYPE zotc_doc_st_status VALUE 'UNDERCLEARENCE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_onhldbd TYPE zotc_doc_st_status VALUE 'ONHOLDBADADDR' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_heldfoc TYPE zotc_doc_st_status VALUE 'HELDFOCOLLEC' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_rettosh TYPE zotc_doc_st_status VALUE 'RETTOSHIPPER' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_onhold TYPE zotc_doc_st_status VALUE 'ONHOLD' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_scheddl TYPE zotc_doc_st_status VALUE 'SCHEDFORDEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_intrnst TYPE zotc_doc_st_status VALUE 'INTRANSIT' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_dstryd TYPE zotc_doc_st_status VALUE 'DESTROYED' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_dummyshp TYPE zotc_doc_st_status VALUE 'DUMMYSHIPMENT' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_outforpc TYPE zotc_doc_st_status VALUE 'OUTFORPICKUP' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_pcattfail TYPE zotc_doc_st_status VALUE 'PICKUPATTFAIL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_arrsrthub TYPE zotc_doc_st_status VALUE 'ARRIVEDATSRTHUB' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_stat_fareycanc TYPE zotc_doc_st_status VALUE 'FAREYECANCELLED' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0010 TYPE zca_enhid VALUE 'OTC-IB-I0010' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0011 TYPE zca_enhid VALUE 'OTC-IB-I0011' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0037 TYPE zca_enhid VALUE 'OTC-IB-I0037' ##NO_TEXT.
    CONSTANTS gc_rtl_ib_i0002 TYPE zca_enhid VALUE 'RTL-IB-I0002' ##NO_TEXT.
    CONSTANTS gc_otc_ib_i0011_trntype_cancel TYPE ztranscntype VALUE 'CANCEL' ##NO_TEXT.
    CONSTANTS:
      BEGIN OF gc_otc_e0030_load,
        p_full  TYPE string VALUE 'P_FULL',
        p_delta TYPE string VALUE 'P_DELTA',
        p_date  TYPE string VALUE 'SO_DATE',
      END OF gc_otc_e0030_load .
    CONSTANTS:
      BEGIN OF gc_otc_e0030_load_txt,
        p_full  TYPE string VALUE 'FULL LOAD',
        p_delta TYPE string VALUE 'DELTA LOAD',
        p_date  TYPE string VALUE 'CREATION DATE',
      END OF gc_otc_e0030_load_txt .
    CONSTANTS gc_otc_f0011 TYPE zca_enhid VALUE 'OTC-F0011' ##NO_TEXT.
    CONSTANTS gc_logo_actioncode TYPE z_i_ca_parameter-actioncode VALUE 'LOGO' ##NO_TEXT.
    CONSTANTS gc_company_code TYPE z_i_ca_parameter-propname1 VALUE 'COMPANY_CODE' ##NO_TEXT.
    CONSTANTS gc_logo_name TYPE z_i_ca_parameter-propname2 VALUE 'LOGO_NAME' ##NO_TEXT.
    CONSTANTS gc_zz1_stown_plt TYPE z_i_ca_parameter-propname2 VALUE 'ZZ1_STOWN_PLT' ##NO_TEXT.
    CONSTANTS gc_item_category TYPE z_i_ca_parameter-propname3 VALUE 'ITEM_CATEGORY' ##NO_TEXT.
    CONSTANTS gc_active TYPE z_i_ca_parameter-propname4 VALUE 'ACTIVE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0007_bapp_sfcc TYPE zboundary_app VALUE 'SFCC' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054_bapp_magento TYPE zboundary_app VALUE 'MAGENTO' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0054 TYPE zca_enhid VALUE 'OTC-OB-I0054' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_del TYPE zeventcode VALUE 'DEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_val1 TYPE zchar1 VALUE '1' ##NO_TEXT.
    CONSTANTS gc_otc_e0020 TYPE zca_enhid VALUE 'OTC-E0020' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_action_code TYPE zca_enhid VALUE 'VALIDATION' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_auart TYPE z_i_ca_parameter-propname2 VALUE 'AUART' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_action_reject TYPE zca_enhid VALUE 'REJECT_REASON' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_fc TYPE char2 VALUE 'FC' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_pi TYPE char2 VALUE 'PI' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_pq TYPE char2 VALUE 'PQ' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_fullc TYPE char2 VALUE 'FC' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_bgc TYPE char2 VALUE 'BA' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_parq TYPE char2 VALUE 'PQ' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_action_ewm TYPE zca_enhid VALUE 'EWM' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_workstation TYPE z_i_ca_parameter-propname1 VALUE 'WORKSTATION' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_location TYPE z_i_ca_parameter-propname1 VALUE 'LOCATION' ##NO_TEXT.
    CONSTANTS gc_otc_e0020_items TYPE z_i_ca_parameter-propname3 VALUE 'ITEMS' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_epoch TYPE zchar6 VALUE 'EPOCH' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_epochtime TYPE timestamp VALUE '19700101000000' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_num TYPE zevnttime VALUE '0123456789' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_sec TYPE zchar6 VALUE '19080' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_unit TYPE msehi VALUE 'S' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0022_dec_code TYPE msr_inspection_code VALUE '0010' ##NO_TEXT.
    CONSTANTS gc_otc_dc_0022_001 TYPE zca_enhid VALUE 'OTC-OB-I0022-001' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0053_yes TYPE zexitdc VALUE 'YES' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0004_create TYPE ztranscntype VALUE 'CREATE' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0004_cancel TYPE ztranscntype VALUE 'CANCEL' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0004_cashod TYPE zpaymnttype VALUE 'CASHOD' ##NO_TEXT.
    CONSTANTS gc_otc_ob_i0004_cod TYPE zpaymnttype VALUE 'COD' ##NO_TEXT.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_atg_otc_constants IMPLEMENTATION.
ENDCLASS.
