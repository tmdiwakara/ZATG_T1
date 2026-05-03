class ZCL_RET_OB_SO_GAP definition
  public
  final
  create public .

public section.

  types GTY_SALES type Z_R_RET_OB_SO_GAP .
  types:
    GTT_sales type standard table of GTY_sales .

  methods SEND_SOD_GAP
    importing
      !IT_SO_GAP type GTT_SALES .
  methods UPDATE_BATCH_GAP
    importing
      !IT_BATCH_SO_GAP type GTT_SALES
      !IV_GUID type SYSUUID_C32 optional
      !IV_COUNTRY type LAND1
      !IV_FILE_COUNT type CHAR9 optional
      !IV_CURRENT_BATCH type CHAR9 optional
    exporting
      !ES_SEND_SINV type ZRET_RET_SO_GAP_OUT_DT
      !ES_SEND_STRANS type ZRET_RET_SO_GAP_OUT_DT
      !ES_SEND_TRAFFIC type ZRET_RET_SO_GAP_OUT_DT .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_RET_OB_SO_GAP IMPLEMENTATION.


METHOD send_sod_gap.
*&---------------------------------------------------------------------*
*& Class Methods SEND_SOD_GAP.                                         *
*&---------------------------------------------------------------------*
*& Title        :  The method is defined to send all SOD data
*&                 to GAP
*& Item Ref     :  RICEF ATG-RTL-OB-I0033
*& Date         :  17/09/2025
*& Author       :  Sandeep / TM6702
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX                 *
*&---------------------------------------------------------------------*
  DATA: ls_send_dt      TYPE zret_ret_so_gap_out_dt,
        ls_gap_str      TYPE zret_ret_so_gap_out_str,
        lt_sales_inv    TYPE zret_sales_inventory_tab,
        ls_sales_inv    TYPE zret_sales_inventory,
        lt_sales_trans  TYPE zret_sales_transaction_tab,
        ls_sales_trans  TYPE zret_sales_transaction,
        ls_header       TYPE zret_header,
        ls_footer       TYPE zret_footer,
        ls_send_sinv    TYPE zret_ret_so_gap_out_dt,
        ls_send_strans  TYPE zret_ret_so_gap_out_dt,
        ls_send_traffic TYPE zret_ret_so_gap_out_dt,
        lt_plant_reg    TYPE zret_plant_code_s_tab,
        ls_plant_reg    TYPE zret_plant_code_s,
        lt_traffic      TYPE zret_traffic_feed_tab,
        ls_traffic      TYPE zret_traffic_feed,
        lv_flag         TYPE abap_boolean.

  TYPES : BEGIN OF lty_batch_so_gap,
            lt_batch_so_gap TYPE z_r_ret_ob_so_gap,
          END OF lty_batch_so_gap.
  TYPES : BEGIN OF lty_country,
            land1 TYPE land1,
          END OF lty_country.

  DATA : lt_country       TYPE TABLE OF lty_country,
         lt_filter_so_gap TYPE TABLE OF z_r_ret_ob_so_gap,
         lt_batch_so_gap  TYPE TABLE OF z_r_ret_ob_so_gap.

  DATA : lv_batch_size    TYPE zca_param_prpv1,
         lv_fcount        TYPE c,
         lv_file_count    TYPE c LENGTH '9',
         lc_batch_size    TYPE c LENGTH '9',
         lv_cbatch        TYPE c,
         lv_current_batch TYPE c LENGTH '9'.
  "Cond based on sales order types ZSSO – POS Home Delivery SO, ZRSO – POS Home Delivery Returns
  "Get Batch size
  SELECT SINGLE FROM z_i_ca_parameter
      FIELDS propertyval1
    WHERE ricefid    = @zcl_atg_ret_constants=>gc_rtl_i0033_ricef_id
      AND actioncode = @zcl_atg_ret_constants=>gc_rtl_i0033_act_code
      AND propname1  = @zcl_atg_ret_constants=>gc_rtl_i0033_prop_name
      INTO @lv_batch_size.

  IF sy-subrc = 0.
    lc_batch_size = lv_batch_size. "#EC CI_CONV_OK
  ENDIF.

*Fetching data from CDS
  IF it_so_gap IS INITIAL.
    SELECT plant,material,billingdocument,billingitem,billingdate,soldtoparty,country,unrestrictedstock,
           currency,invoicedqty,subtotal1,movingprice,transitstock FROM z_r_ret_ob_so_gap INTO TABLE @DATA(lt_so_gap).
    if sy-subrc = 0.
      lv_flag = 'X'.
    endif.
  ELSE.
    APPEND LINES OF it_so_gap TO lt_so_gap.
  ENDIF.

  "Total Count
  DATA(lv_total_count) = lines( lt_so_gap ).

  "Extract Unique Countries
  LOOP AT lt_so_gap INTO DATA(ls_so_gap).
    APPEND ls_so_gap-Country TO lt_country. "#EC CI_CONV_OK
    CLEAR ls_so_gap.
  ENDLOOP.

  SORT lt_country BY table_line.
  DELETE ADJACENT DUPLICATES FROM lt_country COMPARING ALL FIELDS.

  "Traffic Feed File Data
  IF lt_country IS NOT INITIAL.
    SELECT countrycode,plant FROM i_plant FOR ALL ENTRIES IN @lt_country WHERE countrycode = @lt_country-land1
      INTO TABLE @DATA(lt_plant).
    IF lt_plant IS NOT INITIAL AND sy-subrc = 0.
      "Fetch all GAP plants
      SELECT objectkey FROM z_i_ret_characterstics FOR ALL ENTRIES IN @lt_plant WHERE objectkey = @lt_plant-plant
      INTO TABLE @DATA(lt_ausp).
      if sy-subrc = 0.
        lv_flag = 'X'.
      endif.
    ENDIF.
  ENDIF.

  "Loop per country
  LOOP AT lt_country INTO DATA(ls_country).
    "To Fetch Specific Country records
    LOOP AT lt_so_gap INTO ls_so_gap WHERE country = ls_country-land1.
      APPEND ls_so_gap TO lt_filter_so_gap.
      CLEAR ls_so_gap.
    ENDLOOP.
    "Total Count
    DATA(lv_slsinv_count) = lines( lt_filter_so_gap ).
    "Total File Count
    DATA(lv_actual_batch_size) = lv_batch_size.
    "Get first 20,000 records into batch
    IF lv_slsinv_count < lv_batch_size.
      lv_actual_batch_size = lv_slsinv_count.
      CONDENSE lv_actual_batch_size.
    ENDIF.

    "Split into batches dynamically
    LOOP AT lt_filter_so_gap ASSIGNING FIELD-SYMBOL(<lf_filter_so_gap>) GROUP BY ( batch_num = ( ( sy-tabix - 1 ) DIV lv_actual_batch_size )  + 1 )
         INTO DATA(ls_group). "#EC CI_CONV_OK
      CLEAR lt_batch_so_gap.
      lv_cbatch = ls_group-batch_num.
      lv_current_batch = |{ lv_cbatch  WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.
      lv_file_count = |{ lv_cbatch  WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.
      "Generate Unique GUID based on Region
      TRY.
          DATA(lv_guid) = cl_system_UUID=>create_uuid_c32_static( ).
        CATCH cx_uuid_error.
      ENDTRY.
      LOOP AT GROUP ls_group ASSIGNING FIELD-SYMBOL(<lf_batch_row>).
        APPEND <lf_batch_row> TO lt_batch_so_gap.
      ENDLOOP.

      "Update Batch wise data
      me->update_batch_gap( EXPORTING it_batch_so_gap  = lt_batch_so_gap
                                      iv_country       = ls_country-land1
                                      iv_guid          = lv_guid
                                      iv_file_count    = lv_file_count
                                      iv_current_batch = lv_current_batch
                            IMPORTING es_send_sinv     = ls_send_sinv
                                      es_send_strans   = ls_send_strans ).

      "Traffic Feed
      LOOP AT lt_plant INTO DATA(ls_plant) WHERE countrycode = ls_country-land1.
        READ TABLE lt_ausp INTO DATA(ls_ausp) WITH KEY objectkey = ls_plant-plant.
        IF sy-subrc = 0.
          ls_plant_reg-plant = ls_ausp-objectkey.
          APPEND ls_plant_reg TO lt_plant_reg.
          CLEAR ls_plant_reg.
        ENDIF.
      ENDLOOP.
      ls_traffic-region = ls_country-land1.
      ls_traffic-plant_code = lt_plant_reg.
      APPEND ls_traffic TO lt_traffic.
      CLEAR ls_traffic.

      ls_send_traffic-ret_so_gap_out_dt-traffic_feed = lt_traffic.

      DATA lo_so_gap TYPE REF TO zret_co_ret_so_gap_out.
      TRY.
          lo_so_gap = NEW zret_co_ret_so_gap_out( ).
        CATCH cx_ai_system_fault INTO DATA(lx_cls_msg).
      ENDTRY.

      "Sales Inventory
      TRY.
          CALL METHOD lo_so_gap->send_gap
            EXPORTING
              output = ls_send_sinv.
        CATCH cx_ai_system_fault INTO DATA(lx_msg_sinv).
      ENDTRY.

      "Sales Transaction
      TRY.
          CALL METHOD lo_so_gap->send_gap
            EXPORTING
              output = ls_send_strans.
        CATCH cx_ai_system_fault INTO DATA(lx_msg_strans).
      ENDTRY.

      "Traffic Feed
      TRY.
          CALL METHOD lo_so_gap->send_gap
            EXPORTING
              output = ls_send_traffic.
        CATCH cx_ai_system_fault INTO DATA(lx_msg_traffic).
      ENDTRY.
    ENDLOOP.

    "Delete processed batch records
    DELETE lt_filter_so_gap FROM 1 TO lv_actual_batch_size. "#EC CI_CONV_OK "#EC CI_NOORDER
  ENDLOOP.
ENDMETHOD.


METHOD update_batch_gap.
*&---------------------------------------------------------------------*
*& Class Methods UPDATE_BATCH_GAP.                                     *
*&---------------------------------------------------------------------*
*& Title        :  The method is defined to Update batch files
*&                 to GAP
*& Item Ref     :  RICEF ATG-RTL-OB-I0033
*& Date         :  17/09/2025
*& Author       :  Sandeep / TM6702
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX                 *
*&---------------------------------------------------------------------*
  "Declarations
  DATA: lt_sales_inv    TYPE zret_sales_inventory_tab,
        ls_sales_inv    TYPE zret_sales_inventory,
        lt_sales_trans  TYPE zret_sales_transaction_tab,
        ls_sales_trans  TYPE zret_sales_transaction,
        ls_header       TYPE zret_header,
        ls_footer       TYPE zret_footer,
        lv_cdate        TYPE datum,
        lv_past_date    TYPE datum,
        lv_unrestrict   TYPE labst,
        lt_batch_st_gap TYPE TABLE OF z_r_ret_ob_so_gap,
        lv_flag         TYPE abap_boolean.

  CONSTANTS : lc_kschl TYPE kscha   VALUE 'ZMK0',
              lc_fp1   TYPE fkart   VALUE 'ZFP1',
              lc_e04   TYPE fkart   VALUE 'ZE04',
              lc_e24   TYPE fkart   VALUE 'ZE24',
              lc_lgort TYPE lgort_d VALUE 'MS01',
              lc_rfbsk TYPE rfbsk   VALUE 'C'.

  "Price status code
  if it_batch_so_gap is NOT INITIAL.
  SELECT FROM z_i_a071 FIELDS kschl,werks,matnr FOR ALL ENTRIES IN @it_batch_so_gap
  WHERE kschl = @lc_kschl AND werks = @it_batch_so_gap-plant AND matnr = @it_batch_so_gap-material
  INTO TABLE @DATA(lt_a071).

  IF lt_a071 IS INITIAL AND sy-subrc = 0.
    SELECT FROM z_i_a155 FIELDS kschl,matnr FOR ALL ENTRIES IN @it_batch_so_gap
    WHERE kschl = @lc_kschl AND matnr = @it_batch_so_gap-material
    INTO TABLE @DATA(lt_a155).
  ENDIF.

  IF lt_a155 IS INITIAL AND sy-subrc = 0.
    SELECT FROM z_i_a073 FIELDS kschl,matnr FOR ALL ENTRIES IN @it_batch_so_gap
    WHERE kschl = @lc_kschl AND matnr = @it_batch_so_gap-material
    INTO TABLE @DATA(lt_a073).
    if sy-subrc = 0.
     lv_flag = 'X'.
    endif.
  ENDIF.

  "Style Color Number
  SELECT FROM z_i_ausp FIELDS objek,atwrt FOR ALL ENTRIES IN @it_batch_so_gap
  WHERE objek = @it_batch_so_gap-material INTO TABLE @DATA(lt_ausp).
  if sy-subrc = 0.
    lv_flag = 'X'.
  endif.
 endif.
  " Transaction count
  "Get Past Date
  lv_past_date = cl_abap_Context_info=>get_system_date( ) - 6.
  lv_cdate = cl_abap_Context_info=>get_system_date( ).
  SELECT FROM i_billingdocumentbasic FIELDS BillingDocument,BillingDocumentType,BillingDocumentDate,AccountingTransferStatus,soldtoparty
   WHERE BillingDocumentType IN ( @lc_fp1, @lc_e04, @lc_e24 )
   AND   BillingDocumentDate BETWEEN @lv_past_date AND @lv_cdate
   AND   AccountingTransferStatus = @lc_rfbsk INTO TABLE @DATA(lt_vbrk).

  IF lt_vbrk IS NOT INITIAL AND sy-subrc = 0.
    SELECT FROM i_billingdocumentitembasic FIELDS BILLINGDOCUMENT,PRODUCT,PLANT,subtotal1amount,billingquantity FOR ALL ENTRIES IN @lt_vbrk
    WHERE BillingDocument = @lt_vbrk-BillingDocument INTO TABLE @DATA(lt_vbrp).
    if sy-subrc = 0.
      lv_flag = 'X'.
    endif.
  ENDIF.

  IF lt_vbrp IS NOT INITIAL AND sy-subrc = 0.
    if it_batch_so_gap is not initial.
    SELECT FROM z_i_mard FIELDS MATERIAL,PLANT,STORAGELOCATION,unrestrictedstock FOR ALL ENTRIES IN @it_batch_so_gap
      WHERE plant = @it_batch_so_gap-plant AND storagelocation = @lc_lgort INTO TABLE @DATA(lt_mard).
      if sy-subrc = 0.
      lv_flag = 'X'.
    endif.
    endif.
  ENDIF.

  "Fetch Unrestricted Stock when VBAP entry not exists
  IF lt_ausp IS NOT INITIAL.
    DATA(lt_mard_loc) = lt_mard.
    SORT lt_ausp BY objek.
    LOOP AT lt_mard_loc ASSIGNING FIELD-SYMBOL(<lf_mard>).
      READ TABLE lt_ausp WITH KEY objek = <lf_mard>-material BINARY SEARCH TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        DELETE lt_mard_loc.
      ENDIF.
    ENDLOOP.
  ENDIF.

  "Header Data
  "Unique GUID
  es_send_sinv-ret_so_gap_out_dt-header-transmission_guid      = iv_guid.
  es_send_strans-ret_so_gap_out_dt-header-transmission_guid    = iv_guid.

  es_send_sinv-ret_so_gap_out_dt-header-record_identifier      = zcl_atg_ret_constants=>gc_rtl_i0033_recide.
  es_send_strans-ret_so_gap_out_dt-header-record_identifier    = zcl_atg_ret_constants=>gc_rtl_i0033_recide.

  es_send_sinv-ret_so_gap_out_dt-header-sender_qualifier       = zcl_atg_ret_constants=>gc_rtl_i0033_senqual.
  es_send_strans-ret_so_gap_out_dt-header-sender_qualifier     = zcl_atg_ret_constants=>gc_rtl_i0033_senqual.

  es_send_sinv-ret_so_gap_out_dt-header-sender_id              = zcl_atg_ret_constants=>gc_rtl_i0033_sender.
  es_send_strans-ret_so_gap_out_dt-header-sender_id            = zcl_atg_ret_constants=>gc_rtl_i0033_sender.

  es_send_sinv-ret_so_gap_out_dt-header-receiver_qualifier     = zcl_atg_ret_constants=>gc_rtl_i0033_senqual.
  es_send_strans-ret_so_gap_out_dt-header-receiver_qualifier   = zcl_atg_ret_constants=>gc_rtl_i0033_senqual.

  es_send_sinv-ret_so_gap_out_dt-header-receiver_id            = zcl_atg_ret_constants=>gc_rtl_i0033_recid.
  es_send_strans-ret_so_gap_out_dt-header-receiver_id          = zcl_atg_ret_constants=>gc_rtl_i0033_recid.

  es_send_sinv-ret_so_gap_out_dt-header-transmission_date      = cl_abap_context_info=>get_system_date( ).
  es_send_strans-ret_so_gap_out_dt-header-transmission_date    = cl_abap_context_info=>get_system_date( ).
  DATA(lv_curr_date)                                           = cl_abap_context_info=>get_system_date( ).

  es_send_sinv-ret_so_gap_out_dt-header-transmission_time      = cl_abap_context_info=>get_system_time( ).
  es_send_strans-ret_so_gap_out_dt-header-transmission_time    = cl_abap_context_info=>get_system_time( ).

  es_send_sinv-ret_so_gap_out_dt-header-transaction_type       = zcl_atg_ret_constants=>gc_rtl_i0033_ttype.
  es_send_strans-ret_so_gap_out_dt-header-transaction_type     = zcl_atg_ret_constants=>gc_rtl_i0033_ttype.

  es_send_sinv-ret_so_gap_out_dt-header-application_id         = zcl_atg_ret_constants=>gc_rtl_i0033_applid.
  es_send_strans-ret_so_gap_out_dt-header-application_id       = zcl_atg_ret_constants=>gc_rtl_i0033_applid.

  es_send_sinv-ret_so_gap_out_dt-header-function_id            = zcl_atg_ret_constants=>gc_rtl_i0033_funcid.
  es_send_strans-ret_so_gap_out_dt-header-function_id          = zcl_atg_ret_constants=>gc_rtl_i0033_funcid.

  es_send_sinv-ret_so_gap_out_dt-header-format_code            = zcl_atg_ret_constants=>gc_rtl_i0033_fcode.
  es_send_strans-ret_so_gap_out_dt-header-format_code          = zcl_atg_ret_constants=>gc_rtl_i0033_fcode.

  es_send_sinv-ret_so_gap_out_dt-header-direction_code         = zcl_atg_ret_constants=>gc_rtl_i0033_dcode.
  es_send_strans-ret_so_gap_out_dt-header-direction_code       = zcl_atg_ret_constants=>gc_rtl_i0033_dcode.

  es_send_sinv-ret_so_gap_out_dt-header-effective_date         = cl_abap_context_info=>get_system_date( ).
  es_send_strans-ret_so_gap_out_dt-header-effective_date       = cl_abap_context_info=>get_system_date( ).

  es_send_sinv-ret_so_gap_out_dt-header-customer_retail_country_code    = iv_country. "#EC CI_CONV_OK
  es_send_strans-ret_so_gap_out_dt-header-customer_retail_country_code  = iv_country. "#EC CI_CONV_OK

  es_send_sinv-ret_so_gap_out_dt-header-file_number          = |{ iv_current_batch WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.
  es_send_strans-ret_so_gap_out_dt-header-file_number        = |{ iv_current_batch WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.

  es_send_sinv-ret_so_gap_out_dt-header-total_file_count     = |{ iv_file_count  WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.
  es_send_strans-ret_so_gap_out_dt-header-total_file_count   = |{ iv_file_count  WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.

  es_send_sinv-ret_so_gap_out_dt-header-file_type            = zcl_atg_ret_constants=>gc_rtl_i0033_slsinv.
  es_send_strans-ret_so_gap_out_dt-header-file_type          = zcl_atg_ret_constants=>gc_rtl_i0033_slstxn.

  es_send_sinv-ret_so_gap_out_dt-header-file_name     = |{ zcl_atg_ret_constants=>gc_rtl_i0033_sender }_{ iv_country }_{ zcl_atg_ret_constants=>gc_rtl_i0033_slsinv }_{ lv_curr_date }_{ iv_current_batch }|.
  es_send_strans-ret_so_gap_out_dt-header-file_name   = |{ zcl_atg_ret_constants=>gc_rtl_i0033_sender }_{ iv_country }_{ zcl_atg_ret_constants=>gc_rtl_i0033_slstxn }_{ lv_curr_date }_{ iv_current_batch }|.

  LOOP AT it_batch_so_gap ASSIGNING FIELD-SYMBOL(<lf_batch_so_gap>).
    "Item
    ls_sales_inv-week_ending_date               = cl_abap_context_info=>get_system_date( ).
    ls_sales_trans-week_ending_date             = cl_abap_context_info=>get_system_date( ).

    ls_sales_inv-customer_id                    = zcl_atg_ret_constants=>gc_rtl_i0033_sender.
    ls_sales_trans-customer_id                  = zcl_atg_ret_constants=>gc_rtl_i0033_sender.

    ls_sales_inv-country_code                   = <lf_batch_so_gap>-Country. "#EC CI_CONV_OK
    ls_sales_trans-country_code                 = <lf_batch_so_gap>-Country. "#EC CI_CONV_OK

    ls_sales_inv-location_id                    = <lf_batch_so_gap>-plant.
    ls_sales_trans-location_id                  = <lf_batch_so_gap>-plant.

    "Get Total No of Sales Transactions
    APPEND LINES OF it_batch_so_gap TO lt_batch_st_gap.
    DATA(lv_kunag) = |{ <lf_batch_so_gap>-Plant  WIDTH = 10 PAD = '0' ALIGN = RIGHT }|.
*    "Get Past Date
    DATA(lv_st_count) = REDUCE i( INIT ls_sold = 0 FOR ls_kunag IN lt_vbrk WHERE ( soldtoparty = lv_kunag )
                        NEXT ls_sold = ls_sold + 1 ).
    ls_sales_trans-transaction_count = lv_st_count.
    "Style Color Number
    READ TABLE lt_ausp INTO DATA(ls_ausp) WITH KEY objek = <lf_batch_so_gap>-material.
    IF sy-subrc = 0.
      ls_sales_inv-style_color_number  = ls_ausp-atwrt. "#EC CI_CONV_OK
    ENDIF.

    "Price status code
    READ TABLE lt_a071 INTO DATA(ls_a071) WITH KEY matnr = <lf_batch_so_gap>-Material
                                                   werks = <lf_batch_so_gap>-plant
                                                   kschl = lc_kschl.
    IF sy-subrc = 0.
      ls_sales_inv-price_status_code  = zcl_atg_ret_constants=>gc_rtl_i0033_mark.
    ENDIF.

    IF ls_sales_inv-price_status_code IS INITIAL.
      READ TABLE lt_a155 INTO DATA(ls_a155) WITH KEY matnr = <lf_batch_so_gap>-Material
                                                     kschl = lc_kschl.
      IF sy-subrc = 0.
        ls_sales_inv-price_status_code  = zcl_atg_ret_constants=>gc_rtl_i0033_mark.
      ENDIF.
    ENDIF.

    IF ls_sales_inv-price_status_code IS INITIAL.
      READ TABLE lt_a073 INTO DATA(ls_a073) WITH KEY matnr = <lf_batch_so_gap>-Material
                                                     kschl = lc_kschl.
      IF sy-subrc = 0.
        ls_sales_inv-price_status_code  = zcl_atg_ret_constants=>gc_rtl_i0033_mark.
      ENDIF.
    ENDIF.

    IF ls_sales_inv-price_status_code IS INITIAL.
      ls_sales_inv-price_status_code  = zcl_atg_ret_constants=>gc_rtl_i0033_ret.
    ENDIF.

    ls_sales_inv-currency_code                  = <lf_batch_so_gap>-currency. "#EC CI_CONV_OK
    ls_sales_inv-transfer_to_clearance_indicato = zcl_atg_ret_constants=>gc_rtl_i0033_clind.
    DATA(lv_subtotal) = REDUCE i_billingdocumentitembasic-subtotal1amount( INIT ls_sum = 0 FOR ls_data IN lt_vbrp
                        WHERE ( product = <lf_batch_so_gap>-material AND plant = <lf_batch_so_gap>-plant )
                        NEXT ls_sum = ls_sum + ls_data-subtotal1amount ).
    ls_sales_inv-retail_sales_amount            = lv_subtotal.
    ls_sales_inv-cost_sales_amount              = <lf_batch_so_gap>-MovingPrice * lv_subtotal. "#EC CI_CONV_OK


    "Unit Sales Quantity Summation
    DATA(lv_sqty) = REDUCE i_billingdocumentitembasic-billingquantity( INIT ls_sum = 0 FOR ls_sqty IN lt_vbrp
                     WHERE ( product = <lf_batch_so_gap>-material AND plant = <lf_batch_so_gap>-plant )
                      NEXT ls_sum = ls_sum + ls_sqty-billingquantity ).
    ls_sales_inv-unit_sales_quantity            = lv_sqty.
    READ TABLE lt_vbrp INTO DATA(ls_vbrp) WITH KEY product  = <lf_batch_so_gap>-material
                                                     plant  = <lf_batch_so_gap>-plant.
    IF sy-subrc = 0.
      READ TABLE lt_mard INTO DATA(ls_mard) WITH KEY material = <lf_batch_so_gap>-material
                                                     plant    = <lf_batch_so_gap>-plant.
      IF sy-subrc = 0.
        lv_unrestrict = ls_mard-unrestrictedstock.
      ENDIF.
    ENDIF.

    "Delete Materials which are not in AUSP of Type Supplier GlobalSKU
    IF lv_unrestrict IS INITIAL.
      READ TABLE lt_mard_loc INTO DATA(ls_mard_loc) WITH KEY material = <lf_batch_so_gap>-material
                                                                plant = <lf_batch_so_gap>-plant.
      IF sy-subrc = 0.
        lv_unrestrict = ls_mard_loc-unrestrictedstock.
      ENDIF.
    ENDIF.

    ls_sales_inv-unit_on_hand_eopquantity       = lv_unrestrict + <lf_batch_so_gap>-TransitStock. "#EC CI_CONV_OK
    ls_sales_inv-cost_on_hand_eopamount         = <lf_batch_so_gap>-MovingPrice * ls_sales_inv-unit_on_hand_eopquantity. "#EC CI_CONV_OK
    APPEND ls_sales_inv TO lt_sales_inv.
    APPEND ls_sales_trans TO lt_sales_trans.
    CLEAR: ls_sales_inv,ls_sales_trans,lt_batch_st_gap,lv_subtotal,lv_unrestrict,ls_mard,ls_mard_loc,lv_sqty.
  ENDLOOP.

  "Remove Duplicates in Sales Transaction,Traffic Feed
  SORT lt_sales_trans BY country_code location_id.
  DELETE ADJACENT DUPLICATES FROM lt_sales_trans COMPARING location_id country_code.
  SORT lt_sales_inv BY location_id retail_sales_amount cost_sales_amount unit_sales_quantity unit_on_hand_eopquantity.
  DELETE ADJACENT DUPLICATES FROM lt_sales_inv COMPARING location_id retail_sales_amount cost_sales_amount unit_sales_quantity unit_on_hand_eopquantity.
  "Footer Data
  "Total Count Footer
  DATA(lv_slsinv_foot) = lines( lt_sales_inv ) + 2.
  DATA(lv_slstrans_foot) = lines( lt_sales_trans ) + 2.

  es_send_sinv-ret_so_gap_out_dt-footer-record_identifier    = zcl_atg_ret_constants=>gc_rtl_i0033_frecid.
  es_send_strans-ret_so_gap_out_dt-footer-record_identifier  = zcl_atg_ret_constants=>gc_rtl_i0033_frecid.

  es_send_sinv-ret_so_gap_out_dt-footer-total_record_count    = |{ lv_slsinv_foot WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.
  es_send_strans-ret_so_gap_out_dt-footer-total_record_count  = |{ lv_slstrans_foot WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.

  es_send_sinv-ret_so_gap_out_dt-footer-file_number    = |{ es_send_sinv-ret_so_gap_out_dt-header-file_number WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.
  es_send_strans-ret_so_gap_out_dt-footer-file_number  = |{ es_send_strans-ret_so_gap_out_dt-header-file_number WIDTH = 9 PAD = '0' ALIGN = RIGHT }|.

  IF lt_sales_inv IS NOT INITIAL.
    es_send_sinv-ret_so_gap_out_dt-sales_inventory = lt_sales_inv.
  ENDIF.

  IF lt_sales_trans IS NOT INITIAL.
    es_send_strans-ret_so_gap_out_dt-sales_transaction = lt_sales_trans.
  ENDIF.

ENDMETHOD.
ENDCLASS.
