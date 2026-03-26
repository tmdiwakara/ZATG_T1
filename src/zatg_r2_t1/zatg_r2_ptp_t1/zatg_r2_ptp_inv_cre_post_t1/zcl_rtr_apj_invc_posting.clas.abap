CLASS zcl_rtr_apj_invc_posting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

    TYPES:
      BEGIN OF gty_job_params,
        alloc_type   TYPE c LENGTH 1,
        invoice_year TYPE gjahr,
        quarter      TYPE c LENGTH 1,
        period       TYPE c LENGTH 3,
        create_ap    TYPE c LENGTH 1,
      END OF gty_job_params .
    TYPES:
      BEGIN OF gty_posting_result,
        success        TYPE abap_bool,
        company_code   TYPE bukrs,
        fiscal_year    TYPE gjahr,
        accounting_doc TYPE belnr_d,
        message        TYPE string,
      END OF gty_posting_result .
    TYPES:
      gtt_posting_results TYPE TABLE OF gty_posting_result WITH DEFAULT KEY .
    TYPES:
      BEGIN OF gty_gl_line_item,
        gl_account    TYPE hkont,
        amount        TYPE wrbtr,
        text          TYPE sgtxt,
        profit_center TYPE prctr,
        taxcode       TYPE mwskz,
      END OF gty_gl_line_item .
    TYPES:
      gtt_gl_line_items TYPE TABLE OF ZCL_RTR_INVOICE_LOGS=>gty_gl_line_item WITH DEFAULT KEY .

    METHODS execute
      IMPORTING
        !is_params    TYPE gty_job_params
      EXPORTING
        VALUE(eo_log) TYPE REF TO if_bali_log .
    METHODS post_ar_invoice
      IMPORTING
        !iv_company_code  TYPE bukrs
        !is_debtor_item   TYPE zcl_rtr_ar_invoice_posting=>gty_debtor_item
        !is_tax_item      TYPE zcl_rtr_ar_invoice_posting=>gty_tax_item
        !it_gl_items      TYPE gtt_gl_line_items
        !iv_currency      TYPE waers
        !iv_posting_date  TYPE budat
        !iv_document_date TYPE bldat
        !iv_text          TYPE sgtxt OPTIONAL
      RETURNING
        VALUE(rs_result)  TYPE gty_posting_result .
    METHODS post_ap_invoice
      IMPORTING
        !iv_company_code  TYPE bukrs
        !iv_vendor        TYPE lifnr
        !it_gl_items      TYPE gtt_gl_line_items
        !iv_currency      TYPE waers
        !iv_posting_date  TYPE bldat
        !iv_document_date TYPE bldat
        !iv_text          TYPE sgtxt OPTIONAL
      RETURNING
        VALUE(rs_result)  TYPE gty_posting_result .
  PRIVATE SECTION.
    CONSTANTS:
      gc_param_alloc     TYPE c LENGTH 8 VALUE 'P_ALLOC',
      gc_param_year      TYPE c LENGTH 8 VALUE 'P_YEAR',
      gc_param_quarter   TYPE c LENGTH 8 VALUE 'P_QTR',
      gc_param_period    TYPE c LENGTH 8 VALUE 'P_PERIOD',
      gc_param_create_ap TYPE c LENGTH 8 VALUE 'P_CREAP',
      gc_log_object      TYPE balobj_d   VALUE 'ZPTPLOG',
      gc_log_subobject   TYPE balsubobj  VALUE 'ZPTPINVOPOST'.

    DATA: mo_log TYPE REF TO if_bali_log.

    METHODS:
      initialize_log
        IMPORTING
          iv_external_id TYPE string OPTIONAL,

      add_log_message
        IMPORTING
          iv_type   TYPE symsgty DEFAULT 'I'
          iv_id     TYPE symsgid DEFAULT 'ZPTPLOG'
          iv_number TYPE symsgno DEFAULT '001'
          iv_text   TYPE string OPTIONAL
          iv_var1   TYPE simple OPTIONAL
          iv_var2   TYPE simple OPTIONAL
          iv_var3   TYPE simple OPTIONAL
          iv_var4   TYPE simple OPTIONAL,


      save_log.

    METHODS:
      create_tracking_entry
        IMPORTING
          iv_alloc_type     TYPE c
          iv_invoice_year   TYPE gjahr
          iv_quarter        TYPE c
          iv_period         TYPE c
          iv_bukrs_sender   TYPE bukrs
          iv_belnr_sender   TYPE belnr_d OPTIONAL
          iv_bukrs_receiver TYPE bukrs.

ENDCLASS.



CLASS zcl_rtr_apj_invc_posting IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    " Define parameters for the Application Job
    et_parameter_def = VALUE #(
      ( selname        = gc_param_alloc
        kind           = if_apj_dt_exec_object=>parameter
        datatype       = 'C'
        length         = 1
        param_text     = 'Allocation Type'
        changeable_ind = abap_true )
      ( selname        = gc_param_year
        kind           = if_apj_dt_exec_object=>parameter
        datatype       = 'GJAHR'
        length         = 4
        param_text     = 'Invoice Year'
        changeable_ind = abap_true )
      ( selname        = gc_param_quarter
        kind           = if_apj_dt_exec_object=>parameter
        datatype       = 'C'
        length         = 1
        param_text     = 'Quarter'
        changeable_ind = abap_true )
      ( selname        = gc_param_period
        kind           = if_apj_dt_exec_object=>parameter
        datatype       = 'C'
        length         = 3
        param_text     = 'Period'
        changeable_ind = abap_true )
      ( selname        = gc_param_create_ap
        kind           = if_apj_dt_exec_object=>parameter
        datatype       = 'C'
        length         = 1
        param_text     = 'Create AP Invoice'
        changeable_ind = abap_true ) ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    " Extract parameters from job context
    DATA ls_params TYPE gty_job_params.

    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN gc_param_alloc.
          ls_params-alloc_type = ls_parameter-low.
        WHEN gc_param_year.
          ls_params-invoice_year = ls_parameter-low.
        WHEN gc_param_quarter.
          ls_params-quarter = ls_parameter-low.
        WHEN gc_param_period.
          ls_params-period = ls_parameter-low.
        WHEN gc_param_create_ap.
          ls_params-create_ap = ls_parameter-low.
      ENDCASE.
    ENDLOOP.

    " Call the actual processing logic
    execute( ls_params ).
  ENDMETHOD.


  METHOD execute.

*    DATA: ls_ar_result TYPE zrtrpostingresult_s.

    DATA(lo_obj) = NEW zcl_rtr_invoice_logs( ).

    " Initialize application log
    DATA(lv_log_id) = |INV_POST_{ is_params-invoice_year }_{ cl_abap_context_info=>get_system_date( ) }|.
    initialize_log( lv_log_id ).

    add_log_message(
      iv_type = 'I'
      iv_text = |Invoice Posting Job Started - Year: { is_params-invoice_year }, Type: { is_params-alloc_type }| ).

    " Determine company code based on allocation type
    DATA lt_company_codes TYPE zcl_rtr_ar_invoice_posting=>gtt_company_codes.
    DATA lv_company_code TYPE bukrs.
    DATA lv_customer TYPE kunnr.
    DATA lv_vendor TYPE lifnr.

    " Set company code and business partners based on allocation type
    CASE is_params-alloc_type.
      WHEN 'H'.  " Allocation type H: AR only (Company 1000)
        lv_company_code = '1000'.
        lv_customer = '0000100001'.  " Example customer
      WHEN 'R'.  " Allocation type R: AR + AP (Company 1100)
        lv_company_code = '1100'.
        lv_customer = '0000100002'.  " Example customer
        lv_vendor = '0000200001'.    " Example vendor
      WHEN OTHERS.
        RETURN.  " Invalid allocation type
    ENDCASE.

    " Calculate posting date (end of period)
    DATA lv_month TYPE i.
    DATA lv_period_end TYPE bldat.

    IF is_params-quarter IS NOT INITIAL AND is_params-period IS NOT INITIAL AND
      is_params-alloc_type EQ 'H'.
      DATA(lv_period_num) = CONV i( is_params-period ).
      CASE is_params-quarter.
*        WHEN '1'. lv_month = lv_period_num.
*        WHEN '2'. lv_month = lv_period_num + 3.
*        WHEN '3'. lv_month = lv_period_num + 6.
*        WHEN '4'. lv_month = lv_period_num + 9.
*        WHEN OTHERS. lv_month = 12.
***FUT-1221
        WHEN '1'. lv_month = 3.
        WHEN '2'. lv_month = 6.
        WHEN '3'. lv_month = 9.
        WHEN '4'. lv_month = 12.
        WHEN OTHERS. lv_month = 12.
***FUT-1221
      ENDCASE.
    ELSEIF is_params-quarter IS NOT INITIAL AND is_params-alloc_type EQ 'H'.
      CASE is_params-quarter.
        WHEN '1'. lv_month = 3.
        WHEN '2'. lv_month = 6.
        WHEN '3'. lv_month = 9.
        WHEN '4'. lv_month = 12.
        WHEN OTHERS. lv_month = 12.
      ENDCASE.
    ELSEIF is_params-period IS NOT INITIAL.
      lv_month = CONV i( is_params-period ).
*      IF lv_month < 1 OR lv_month > 12.
*        lv_month = 12.
*      ENDIF.
    ELSE.
      lv_month = 12.
    ENDIF.

    IF lv_month < 1 OR lv_month > 12.
      lv_month = 12.
    ENDIF.

    " Calculate last day of month with correct leap year logic
    DATA lv_last_day TYPE i.
    IF lv_month = 2.
      " Check for leap year
      IF ( is_params-invoice_year MOD 4 = 0 AND is_params-invoice_year MOD 100 <> 0 )
         OR ( is_params-invoice_year MOD 400 = 0 ).
        lv_last_day = 29.
      ELSE.
        lv_last_day = 28.
      ENDIF.
    ELSEIF lv_month = 4 OR lv_month = 6 OR lv_month = 9 OR lv_month = 11.
      lv_last_day = 30.
    ELSE.
      lv_last_day = 31.
    ENDIF.

    DATA(lv_month_str) = |{ lv_month WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
    DATA(lv_day_str) = |{ lv_last_day WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
    lv_period_end = |{ is_params-invoice_year }{ lv_month_str }{ lv_day_str }|.

    add_log_message(
      iv_type = 'I'
      iv_text = |Date Calculation: Month={ lv_month }, LastDay={ lv_last_day }, MonthStr={ lv_month_str }, DayStr={ lv_day_str }, PeriodEnd={ lv_period_end }| ).

    " Get AR invoices from processor
    add_log_message(
      iv_type = 'I'
      iv_text = |Fetching AR invoices for company={ lv_company_code }, year={ is_params-invoice_year }| ).

    IF is_params-alloc_type EQ 'H'.

      DATA(lt_ar_invoices) = NEW zcl_rtr_ar_invoice_posting( )->process_ar_invoices(
        it_company_codes   = VALUE #( ( lv_company_code ) )
        it_gl_accounts     = VALUE #( ( '0025540002' ) )
        iv_year            = is_params-invoice_year
        iv_quarter         = CONV #( is_params-quarter )
        iv_period_end_date = lv_period_end ).

    ELSEIF is_params-alloc_type EQ 'R'.

      DATA(lt_company) = NEW zcl_rtr_ar_invoice_posting( )->get_retail_company( iv_setid = 'RET_CC' ).

      CLEAR lt_ar_invoices.
      lt_ar_invoices = NEW zcl_rtr_ar_invoice_posting( )->process_ar_invoices_retail(
        it_company_codes   = lt_company
        iv_period          = is_params-period
        it_gl_accounts     = VALUE #( ( '0090000198' ) ( '0090000199' ) )
        iv_year            = is_params-invoice_year
        iv_period_end_date = lv_period_end ).

    ENDIF.

    add_log_message(
      iv_type = 'I'
      iv_text = |AR invoices fetched: { lines( lt_ar_invoices ) } invoices to process| ).

    " Process each AR invoice
    DATA lv_invoice_counter TYPE i VALUE 0.
    DATA lv_total_ar_amount TYPE wrbtr VALUE 0.
    DATA lv_success_count TYPE i VALUE 0.
    DATA lv_error_count TYPE i VALUE 0.

    LOOP AT lt_ar_invoices INTO DATA(ls_ar_invoice).
      lv_invoice_counter = lv_invoice_counter + 1.

      add_log_message(
        iv_type = 'I'
        iv_text = |--- Processing Invoice { lv_invoice_counter } of { lines( lt_ar_invoices ) } ---| ).

      add_log_message(
        iv_type = 'I'
        iv_text = |Company Code: { ls_ar_invoice-header-company_code }| ).
      add_log_message(
        iv_type = 'I'
        iv_text = |Document Date: { ls_ar_invoice-header-document_date }, Posting Date: { ls_ar_invoice-header-posting_date }| ).
      add_log_message(
        iv_type = 'I'
        iv_text = |Header Text: { ls_ar_invoice-header-doc_header_text }| ).
      add_log_message(
        iv_type = 'I'
        iv_text = |Debtor Customer: { ls_ar_invoice-debtor_item-debtor_customer }| ).
      add_log_message(
        iv_type = 'I'
        iv_text = |AR Amount: { ls_ar_invoice-debtor_item-amount_in_trans_curr } { ls_ar_invoice-debtor_item-currency_code }| ).
      add_log_message(
        iv_type = 'I'
        iv_text = |Tax Code: { ls_ar_invoice-tax_item-tax_code }, Tax Base: { ls_ar_invoice-tax_item-tax_base_amount }| ).

      " Convert GL items from AR invoice structure to posting structure
      DATA lt_gl_items TYPE gtt_gl_line_items.
      CLEAR lt_gl_items.

      add_log_message(
        iv_type = 'I'
        iv_text = |  GL Items ({ lines( ls_ar_invoice-gl_items ) } items):| ).

      DATA lv_total_debit TYPE wrbtr VALUE 0.
      DATA lv_total_credit TYPE wrbtr VALUE 0.

      LOOP AT ls_ar_invoice-gl_items INTO DATA(ls_gl_item_ar).
        " Log each GL item
        add_log_message(
          iv_type = 'I'
          iv_text = |GL { ls_gl_item_ar-gl_account }: { ls_gl_item_ar-amount_in_trans_curr } ({ ls_gl_item_ar-dr_cr_indicator }) PrCtr={ ls_gl_item_ar-profit_center }| ).

        " Track debit/credit totals for balance verification
        IF ls_gl_item_ar-dr_cr_indicator = 'S'.
          lv_total_debit = lv_total_debit + ls_gl_item_ar-amount_in_trans_curr.
        ELSE.
          lv_total_credit = lv_total_credit + abs( ls_gl_item_ar-amount_in_trans_curr ).
        ENDIF.

*        lv_total_credit *= -1.
***FUT-1221
        IF ls_gl_item_ar-gl_account NE '0080000003'.
          DATA lv_trans_curr TYPE wrbtr.
          lv_trans_curr = abs( ls_gl_item_ar-amount_in_trans_curr ).
        ELSE.
          lv_trans_curr =  ls_gl_item_ar-amount_in_trans_curr.
        ENDIF.
***FUT-1221
        APPEND VALUE #(
          gl_account    = ls_gl_item_ar-gl_account
*          amount        = ls_gl_item_ar-amount_in_trans_curr * -1
          amount        = lv_trans_curr * -1
          profit_center = ls_gl_item_ar-profit_center
          taxcode       = ls_gl_item_ar-tax_code
          text          = |GL { ls_gl_item_ar-gl_account }| ) TO lt_gl_items.
      ENDLOOP.

      " Log balance check
      add_log_message(
        iv_type = 'I'
        iv_text = |  Balance Check: Total Debit={ lv_total_debit }, Total Credit={ lv_total_credit }| ).

      DATA lv_balance_diff TYPE wrbtr.
      lv_balance_diff = lv_total_debit - lv_total_credit.
      IF lv_balance_diff <> 0.
        add_log_message(
          iv_type = 'W'
          iv_text = |  WARNING: Balance difference detected: { lv_balance_diff }| ).
      ELSE.
        add_log_message(
          iv_type = 'S'
          iv_text = |  Balance verified: Debits = Credits| ).
      ENDIF.

      " Validate AR invoice using actual invoice data

      DATA(lv_text) = CONV sgtxt( ls_ar_invoice-header-doc_header_text ).

      IF is_params-alloc_type EQ 'H'.

        DATA(ls_ar_result_val) = lo_obj->validate_ar_invoice(
          iv_company_code  = ls_ar_invoice-header-company_code
          is_debtor_item   = ls_ar_invoice-debtor_item
          is_tax_item      = ls_ar_invoice-tax_item
          it_gl_items      = lt_gl_items
          iv_currency      = ls_ar_invoice-debtor_item-currency_code
          iv_posting_date  = ls_ar_invoice-header-posting_date
          iv_document_date = ls_ar_invoice-header-document_date
          iv_quarter       = is_params-quarter
          iv_year          = is_params-invoice_year
          iv_period        = CONV #( is_params-period )
          iv_header = abap_true
          iv_text          = CONV #( ls_ar_invoice-header-doc_header_text ) ).

      ELSEIF is_params-alloc_type EQ 'R'.

        CLEAR ls_ar_result_val.
        ls_ar_result_val = lo_obj->validate_ar_invoice(
          iv_company_code  = ls_ar_invoice-header-company_code
          is_debtor_item   = ls_ar_invoice-debtor_item
          is_tax_item      = ls_ar_invoice-tax_item
          it_gl_items      = lt_gl_items
          iv_currency      = ls_ar_invoice-debtor_item-currency_code
          iv_posting_date  = ls_ar_invoice-header-posting_date
          iv_document_date = ls_ar_invoice-header-document_date
          iv_quarter       = is_params-quarter
          iv_year          = is_params-invoice_year
          iv_period        = CONV #( is_params-period )
          iv_header = abap_false
          iv_text          = CONV #( ls_ar_invoice-header-doc_header_text ) ).

      ENDIF.
      " Log AR result
      IF ls_ar_result_val-success = abap_true.
        DATA(lv_post) = abap_true.
        add_log_message(
        iv_type = 'S'
        iv_text = |  AR Invoice Validation Successful!| ).
        " Post AP invoice if required (allocation type R)
        IF is_params-create_ap = 'X'.

          add_log_message(
            iv_type = 'I'
            iv_text = |  Fetching AP invoice data for corresponding AR invoice...| ).

          " Fetch AP invoice data using AP invoice processor
          " IMPORTANT: Extract RASSC from AR invoice and use as BUKRS filter for AP
          " AR debtor_customer format: IC{RASSC}, so remove 'IC' prefix to get RASSC
          DATA lv_rassc_from_ar TYPE bukrs.
          lv_rassc_from_ar = lv_company_code.
*          lv_rassc_from_ar = ls_ar_invoice-debtor_item-debtor_customer+2(4)." Extract RASSC by removing 'IC' prefix

          DATA ls_ap_params TYPE zcl_rtr_ap_invoice_processor=>gty_input_params.

          IF is_params-alloc_type EQ 'H'.

            ls_ap_params-company_codes   = VALUE #( ( lv_rassc_from_ar ) ).  " ← ACDOCA-RASSC from AR invoice
            ls_ap_params-fiscal_year     = is_params-invoice_year.
            ls_ap_params-period_from     = CONV poper( lv_month ).
            ls_ap_params-period_to       = CONV poper( lv_month ).
            ls_ap_params-selection_month = CONV zcl_rtr_ap_invoice_processor=>gty_month( lv_month ).
            ls_ap_params-selection_year  = is_params-invoice_year.
            ls_ap_params-to_company      = lv_company_code.
            ls_ap_params-from_company    = ls_ar_invoice-debtor_item-debtor_customer+2(4).
            ls_ap_params-assignment      = ls_ar_invoice-header-assignment.
            ls_ap_params-awref           = ls_ar_invoice-awref.
            ls_ap_params-quarter         = CONV #( is_params-quarter ).

            DATA(lt_ap_invoices) = NEW zcl_rtr_ap_invoice_processor( )->process_ap_invoices_header( ls_ap_params ).

          ELSEIF is_params-alloc_type EQ 'R'.

            CLEAR: lv_rassc_from_ar, ls_ap_params, lt_ap_invoices.
            lv_rassc_from_ar = ls_ar_invoice-debtor_item-debtor_customer+2(4)." Extract RASSC by removing 'IC' prefix
            ls_ap_params-company_codes   = VALUE #( ( lv_rassc_from_ar ) ).  " ← ACDOCA-RASSC from AR invoice
            ls_ap_params-fiscal_year     = is_params-invoice_year.
            ls_ap_params-period_from     = CONV poper( is_params-period ).
            ls_ap_params-period_to       = CONV poper( is_params-period ).
            ls_ap_params-selection_month = CONV zcl_rtr_ap_invoice_processor=>gty_month( lv_month ).
            ls_ap_params-selection_year  = is_params-invoice_year.
            ls_ap_params-to_company      = lv_company_code.
            ls_ap_params-from_company    = ls_ar_invoice-debtor_item-debtor_customer+2(4).
            ls_ap_params-assignment      = ls_ar_invoice-header-assignment.
            ls_ap_params-awref           = ls_ar_invoice-awref.
            ls_ap_params-quarter         = CONV #( is_params-quarter ).

            lt_ap_invoices = NEW zcl_rtr_ap_invoice_processor( )->process_ap_invoices( ls_ap_params ).
          ENDIF.

          add_log_message(
            iv_type = 'I'
            iv_text = |  AP invoices fetched: { lines( lt_ap_invoices ) } invoices| ).


          "Fetch Profit Center
*          DATA(lv_profit_center) = NEW zcl_rtr_ap_invoice_processor( )->get_profit_center( EXPORTING iv_bukrs = ls_ap_params-to_company ).
          DATA(lv_profit_center) = NEW zcl_rtr_ap_invoice_processor( )->get_profit_center( EXPORTING iv_bukrs = ls_ap_params-from_company ).

          " Process each AP invoice
          LOOP AT lt_ap_invoices INTO DATA(ls_ap_invoice).

            add_log_message(
              iv_type = 'I'
              iv_text = |  Validating AP invoice for vendor { ls_ap_invoice-header-invoicing_party }...| ).

            " Convert AP GL items to posting structure
            DATA lt_ap_gl_items TYPE gtt_gl_line_items.
            CLEAR lt_ap_gl_items.

            LOOP AT ls_ap_invoice-gl_items INTO DATA(ls_ap_gl_item).
              IF is_params-alloc_type EQ 'H'.
                APPEND VALUE #(
                  gl_account    = |{ ls_ap_gl_item-gl_account ALPHA = IN }|
                  amount        = abs( ls_ap_gl_item-supplier_invoice_item_amount )
                  profit_center = lv_profit_center
                  taxcode       = ls_ap_invoice-tax_data-tax_code
                  text          = |AP GL { ls_ap_gl_item-gl_account }| ) TO lt_ap_gl_items.

              ELSEIF is_params-alloc_type EQ 'R'.
                APPEND VALUE #(
                  gl_account    = |{ ls_ap_gl_item-gl_account ALPHA = IN }|
                  amount        = abs( ls_ap_gl_item-supplier_invoice_item_amount )
                  profit_center = ls_ap_gl_item-profit_center
                  taxcode       = ls_ap_invoice-tax_data-tax_code
                  text          = |AP GL { ls_ap_gl_item-gl_account }| ) TO lt_ap_gl_items.
              ENDIF.
            ENDLOOP.

            IF NOT ls_ap_invoice-wht_data IS INITIAL.
              APPEND VALUE #(
                gl_account    = |{ ls_ap_invoice-wht_data-wht_account ALPHA = IN }|
                amount        = abs( ls_ap_invoice-wht_data-wht_amount )
                profit_center = ls_ap_invoice-wht_data-wht_profitcenter
                taxcode       = ls_ap_invoice-wht_data-wht_tax_code
                text          = |AP WHT GL { ls_ap_invoice-wht_data-wht_account }| ) TO lt_ap_gl_items.
            ENDIF.


            IF is_params-alloc_type EQ 'H'.
              DATA(ls_ap_result_val) = lo_obj->validate_ap_invoice(
                iv_company_code  = ls_ap_invoice-header-company_code
                iv_vendor        = ls_ap_invoice-header-invoicing_party
                it_gl_items      = lt_ap_gl_items
                iv_currency      = ls_ap_invoice-header-document_currency
                iv_posting_date  = ls_ap_invoice-header-posting_date
                iv_document_date = ls_ap_invoice-header-document_date
                is_tax_item      = CONV #( ls_ap_invoice-tax_data )
                iv_header        = abap_true
                iv_period        = CONV #( is_params-period )
                iv_quarter       = is_params-quarter
                iv_year          = is_params-invoice_year
                is_wht_item      = ls_ap_invoice-wht_data
                iv_text          = CONV #( ls_ap_invoice-header-reference_document_no ) ).

            ELSEIF is_params-alloc_type EQ 'R'.

              CLEAR ls_ap_result_val.
              ls_ap_result_val = lo_obj->validate_ap_invoice(
                iv_company_code  = lv_rassc_from_ar
                iv_vendor        = ls_ap_invoice-header-invoicing_party
                it_gl_items      = lt_ap_gl_items
                iv_currency      = ls_ap_invoice-header-document_currency
                iv_posting_date  = ls_ap_invoice-header-posting_date
                iv_document_date = ls_ap_invoice-header-document_date
                is_tax_item      = CONV #( ls_ap_invoice-tax_data )
                iv_header        = abap_false
                iv_period        = CONV #( is_params-period )
                iv_quarter       = is_params-quarter
                iv_year          = is_params-invoice_year
                is_wht_item      = ls_ap_invoice-wht_data
                iv_text          = CONV #( ls_ap_invoice-header-reference_document_no ) ).
            ENDIF.

            " Log AP result
            IF ls_ap_result_val-success = abap_true.
              lv_post = abap_true.
              add_log_message(
               iv_type = 'S'
               iv_text = |  AP Invoice Validation Successful!| ).
            ELSE.
              CLEAR lv_post.
              lv_error_count = lv_error_count + 1.
              " AP invoice posting failed
              add_log_message(
                iv_type = 'E'
                iv_text = |  AP Invoice Validation FAILED!| ).
              add_log_message(
                iv_type = 'E'
                iv_text = |    Error: { ls_ap_result_val-message }| ).
            ENDIF.
          ENDLOOP.  " End of AP invoices loop
        ENDIF.
      ELSE.
        CLEAR lv_post.
        lv_error_count = lv_error_count + 1.
        " AR invoice posting failed
        add_log_message(
          iv_type = 'E'
          iv_text = |AR Invoice Validation FAILED!| ).
        add_log_message(
          iv_type = 'E'
          iv_text = |  Customer: { ls_ar_invoice-debtor_item-debtor_customer }| ).
        add_log_message(
          iv_type = 'E'
          iv_text = |  Error: { ls_ar_result_val-message }| ).
        CONTINUE.  " Continue to next invoice
      ENDIF.

      IF lv_post EQ abap_true.
        IF is_params-alloc_type EQ 'H'.

          DATA(ls_ar_result) = lo_obj->post_ar_invoice(
            iv_company_code  = ls_ar_invoice-header-company_code
            is_debtor_item   = ls_ar_invoice-debtor_item
            is_tax_item      = ls_ar_invoice-tax_item
            it_gl_items      = lt_gl_items
            iv_currency      = ls_ar_invoice-debtor_item-currency_code
            iv_posting_date  = ls_ar_invoice-header-posting_date
            iv_document_date = ls_ar_invoice-header-document_date
            iv_quarter       = is_params-quarter
            iv_year          = is_params-invoice_year
            iv_period        = CONV #( is_params-period )
            iv_header = abap_true
            iv_text          = CONV #( ls_ar_invoice-header-doc_header_text ) ).

        ELSEIF is_params-alloc_type EQ 'R'.

          CLEAR ls_ar_result.
          ls_ar_result = lo_obj->post_ar_invoice(
            iv_company_code  = ls_ar_invoice-header-company_code
            is_debtor_item   = ls_ar_invoice-debtor_item
            is_tax_item      = ls_ar_invoice-tax_item
            it_gl_items      = lt_gl_items
            iv_currency      = ls_ar_invoice-debtor_item-currency_code
            iv_posting_date  = ls_ar_invoice-header-posting_date
            iv_document_date = ls_ar_invoice-header-document_date
            iv_quarter       = is_params-quarter
            iv_year          = is_params-invoice_year
            iv_period        = CONV #( is_params-period )
            iv_header = abap_false
            iv_text          = CONV #( ls_ar_invoice-header-doc_header_text ) ).

        ENDIF.
        " Log AR result
        IF ls_ar_result-success = abap_true.
          lv_success_count = lv_success_count + 1.
          lv_total_ar_amount = lv_total_ar_amount + ls_ar_invoice-debtor_item-amount_in_trans_curr.

          " AR invoice posted successfully
          add_log_message(
            iv_type = 'S'
            iv_text = |AR Invoice posted successfully!| ).
          add_log_message(
            iv_type = 'S'
            iv_text = |  Document: { ls_ar_result-accounting_doc } / { ls_ar_result-fiscal_year } / { ls_ar_result-company_code }| ).
          add_log_message(
            iv_type = 'S'
            iv_text = |Customer:{ ls_ar_invoice-debtor_item-debtor_customer }, Amount:{ ls_ar_invoice-debtor_item-amount_in_trans_curr } { ls_ar_invoice-debtor_item-currency_code }| ).

          DATA(lv_ar_doc) = ls_ar_result-accounting_doc.

          " Create tracking entry in ZRTR_ALLOC_POST
*        create_tracking_entry(
          lo_obj->create_tracking_entry( EXPORTING iv_alloc_type     = is_params-alloc_type
                                                   iv_invoice_year   = is_params-invoice_year
                                                   iv_quarter        = is_params-quarter
                                                   iv_period         = is_params-period
                                                   iv_bukrs_sender   = ls_ar_result-company_code
                                                   iv_belnr_sender   = ls_ar_result-accounting_doc
*                                                   iv_bukrs_receiver = ls_ar_invoice-header-company_code"FUT 1202
*                                                   iv_bukrs_receiver = lv_rassc_from_ar "FUT 1202
                                                   iv_bukrs_receiver =  ls_ar_invoice-debtor_item-debtor_customer+2(4)" Extract RASSC by removing 'IC' prefix
                                                   iv_bvorg = ls_ar_invoice-bvorg "FUT 1202
                                         IMPORTING es_message        = DATA(ls_message) ).

          IF NOT ls_message IS INITIAL.
            add_log_message(
              iv_type = ls_message-type
              iv_text = CONV #( ls_message-message ) ).
          ENDIF.


          " Post AP invoice if required (allocation type R)
          IF is_params-create_ap = 'X'.

            " Process each AP invoice
            LOOP AT lt_ap_invoices INTO ls_ap_invoice.

              add_log_message(
                iv_type = 'I'
                iv_text = |  Creating AP invoice for vendor { ls_ap_invoice-header-invoicing_party }...| ).

              " Convert AP GL items to posting structure
*              DATA lt_ap_gl_items TYPE gtt_gl_line_items.
              CLEAR lt_ap_gl_items.

              LOOP AT ls_ap_invoice-gl_items INTO ls_ap_gl_item.
                IF is_params-alloc_type EQ 'H'.
                  APPEND VALUE #(
                    gl_account    = |{ ls_ap_gl_item-gl_account ALPHA = IN }|
                    amount        = abs( ls_ap_gl_item-supplier_invoice_item_amount )
                    profit_center = lv_profit_center
                    taxcode       = ls_ap_invoice-tax_data-tax_code
                    text          = |AP GL { ls_ap_gl_item-gl_account }| ) TO lt_ap_gl_items.

                ELSEIF is_params-alloc_type EQ 'R'.
                  APPEND VALUE #(
                    gl_account    = |{ ls_ap_gl_item-gl_account ALPHA = IN }|
                    amount        = abs( ls_ap_gl_item-supplier_invoice_item_amount )
                    profit_center = ls_ap_gl_item-profit_center
                    taxcode       = ls_ap_invoice-tax_data-tax_code
                    text          = |AP GL { ls_ap_gl_item-gl_account }| ) TO lt_ap_gl_items.
                ENDIF.
              ENDLOOP.

              IF NOT ls_ap_invoice-wht_data IS INITIAL.
                APPEND VALUE #(
                  gl_account    = |{ ls_ap_invoice-wht_data-wht_account ALPHA = IN }|
                  amount        = abs( ls_ap_invoice-wht_data-wht_amount )
                  profit_center = ls_ap_invoice-wht_data-wht_profitcenter
                  taxcode       = ls_ap_invoice-wht_data-wht_tax_code
                  text          = |AP WHT GL { ls_ap_invoice-wht_data-wht_account }| ) TO lt_ap_gl_items.
              ENDIF.


              IF is_params-alloc_type EQ 'H'.
                DATA(ls_ap_result) = lo_obj->post_ap_invoice(
                  iv_company_code  = ls_ap_invoice-header-company_code
                  iv_vendor        = ls_ap_invoice-header-invoicing_party
                  it_gl_items      = lt_ap_gl_items
                  iv_currency      = ls_ap_invoice-header-document_currency
                  iv_posting_date  = ls_ap_invoice-header-posting_date
                  iv_document_date = ls_ap_invoice-header-document_date
                  is_tax_item      = CONV #( ls_ap_invoice-tax_data )
                  iv_header        = abap_true
                  iv_period        = CONV #( is_params-period )
                  iv_quarter       = is_params-quarter
                  iv_year          = is_params-invoice_year
                  is_wht_item      = ls_ap_invoice-wht_data
                  iv_text          = CONV #( ls_ap_invoice-header-reference_document_no ) ).

              ELSEIF is_params-alloc_type EQ 'R'.

                CLEAR ls_ap_result.
                ls_ap_result = lo_obj->post_ap_invoice(
                  iv_company_code  = lv_rassc_from_ar
                  iv_vendor        = ls_ap_invoice-header-invoicing_party
                  it_gl_items      = lt_ap_gl_items
                  iv_currency      = ls_ap_invoice-header-document_currency
                  iv_posting_date  = ls_ap_invoice-header-posting_date
                  iv_document_date = ls_ap_invoice-header-document_date
                  is_tax_item      = CONV #( ls_ap_invoice-tax_data )
                  iv_header        = abap_false
                  iv_period        = CONV #( is_params-period )
                  iv_quarter       = is_params-quarter
                  iv_year          = is_params-invoice_year
                  is_wht_item      = ls_ap_invoice-wht_data
                  iv_text          = CONV #( ls_ap_invoice-header-reference_document_no ) ).
              ENDIF.

              " Log AP result
              IF ls_ap_result-success = abap_true.
                lv_success_count = lv_success_count + 1.
                " AP invoice posted successfully
                add_log_message(
                  iv_type = 'S'
                  iv_text = |  AP Invoice posted successfully!| ).
                add_log_message(
                  iv_type = 'S'
                  iv_text = |    Document: { ls_ap_result-accounting_doc } / { ls_ap_result-fiscal_year } / { ls_ap_result-company_code }| ).
                add_log_message(
                  iv_type = 'S'
                  iv_text = |    Vendor: { ls_ap_invoice-header-invoicing_party }, Amount: { ls_ap_invoice-header-invoice_gross_amount } { ls_ap_invoice-header-document_currency }| ).
                add_log_message(
                  iv_type = 'S'
                  iv_text = |    Reference AR Doc: { lv_ar_doc }| ).

                " Create tracking entry for AP invoice
*              create_tracking_entry(
*                iv_alloc_type     = is_params-alloc_type
*                iv_invoice_year   = is_params-invoice_year
*                iv_quarter        = is_params-quarter
*                iv_period         = is_params-period
*                iv_bukrs_sender   = ls_ap_result-company_code
*                iv_belnr_sender   = ls_ap_result-accounting_doc
*                iv_bukrs_receiver = ls_ap_invoice-header-company_code ).

                CLEAR ls_message.
                lo_obj->create_tracking_entry(
                  EXPORTING iv_alloc_type     = is_params-alloc_type
                            iv_invoice_year   = is_params-invoice_year
                            iv_quarter        = is_params-quarter
                            iv_period         = is_params-period
                            iv_bukrs_sender   = ls_ar_result-company_code
                            iv_belnr_sender   = ls_ar_result-accounting_doc
                            iv_bukrs_receiver = ls_ar_invoice-header-company_code
                  IMPORTING es_message        = ls_message ).
                IF NOT ls_message IS INITIAL.
                  add_log_message(
                    iv_type = ls_message-type
                    iv_text = CONV #( ls_message-message ) ).
                ENDIF.


              ELSE.
                lv_error_count = lv_error_count + 1.
                " AP invoice posting failed
                add_log_message(
                  iv_type = 'E'
                  iv_text = |  AP Invoice posting FAILED!| ).
                add_log_message(
                  iv_type = 'E'
                  iv_text = |    Error: { ls_ap_result-message }| ).
              ENDIF.
            ENDLOOP.  " End of AP invoices loop
          ENDIF.
        ELSE.
          lv_error_count = lv_error_count + 1.
          " AR invoice posting failed
          add_log_message(
            iv_type = 'E'
            iv_text = |AR Invoice posting FAILED!| ).
          add_log_message(
            iv_type = 'E'
            iv_text = |  Customer: { ls_ar_invoice-debtor_item-debtor_customer }| ).
          add_log_message(
            iv_type = 'E'
            iv_text = |  Error: { ls_ar_result-message }| ).
          CONTINUE.  " Continue to next invoice
        ENDIF.

      ENDIF.
      CLEAR:lv_post.
    ENDLOOP.  " End of lt_ar_invoices loop

    " Log summary statistics
    add_log_message(
      iv_type = 'I'
      iv_text = |====================================| ).
    add_log_message(
      iv_type = 'I'
      iv_text = |PROCESSING SUMMARY| ).
    add_log_message(
      iv_type = 'I'
      iv_text = |====================================| ).
    add_log_message(
      iv_type = 'I'
      iv_text = |Total AR Invoices Processed: { lv_invoice_counter }| ).
    add_log_message(
      iv_type = 'S'
      iv_text = |Successful Postings (AR + AP): { lv_success_count }| ).

    IF lv_error_count > 0.
      add_log_message(
        iv_type = 'E'
        iv_text = |Failed Postings: { lv_error_count }| ).
    ENDIF.

    add_log_message(
      iv_type = 'I'
      iv_text = |Total AR Amount Posted: { lv_total_ar_amount }| ).
    add_log_message(
      iv_type = 'I'
      iv_text = |Allocation Type: { is_params-alloc_type }| ).
    IF is_params-create_ap = 'X'.
      add_log_message(
        iv_type = 'I'
        iv_text = |AP Invoices Created: YES| ).
    ELSE.
      add_log_message(
        iv_type = 'I'
        iv_text = |AP Invoices Created: NO| ).
    ENDIF.
    add_log_message(
      iv_type = 'I'
      iv_text = |Period: Year={ is_params-invoice_year }, Quarter={ is_params-quarter }, Period={ is_params-period }| ).
    add_log_message(
      iv_type = 'I'
      iv_text = |====================================| ).

    " Finalize log
    add_log_message(
      iv_type = 'I'
      iv_text = |Invoice Posting Job Completed| ).

*    save_log( ).

    eo_log = mo_log.

  ENDMETHOD.


  METHOD post_ar_invoice.
    " Post AR invoice using I_JOURNALENTRYTP RAP Business Object
*    DATA lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
*    DATA ls_je LIKE LINE OF lt_je_deep.
*    DATA lt_gl_items_post LIKE ls_je-%param-_glitems.
*    DATA ls_glitem LIKE LINE OF lt_gl_items_post.
*    DATA lt_ar_items LIKE ls_je-%param-_aritems.
*    DATA ls_ar_items LIKE lt_ar_items.
*    DATA lt_tax_items LIKE ls_je-%param-_taxitems.
*    DATA ls_glitem_control LIKE ls_glitem-%control.
*    DATA lv_cid TYPE abp_behv_cid.
*
*    " Generate unique CID
*    TRY.
*        lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
*      CATCH cx_uuid_error.
*        lv_cid = 'AR001'.
*    ENDTRY.
*
*    " Generate unique reference
*    GET TIME STAMP FIELD DATA(lv_timestamp).
*    DATA(lv_ref) = |AR_{ is_debtor_item-debtor_customer }_{ lv_timestamp }|.
*
*    " Build AR items table - ONE AR item from debtor_item (Sum - WHT)
*    APPEND VALUE #(
*      customer          = is_debtor_item-debtor_customer
*      documentitemtext  = iv_text
*      assignmentreference = lv_ref(18)
*      _currencyamount   = VALUE #(
*        ( currencyrole = '00'
*          currency = iv_currency
*          journalentryitemamount = is_debtor_item-amount_in_trans_curr ) ) ) TO lt_ar_items.
*
*    " Build Tax items table - ONE tax item from tax_item structure
*    IF is_tax_item-tax_code IS NOT INITIAL.
*      APPEND VALUE #(
*        taxcode = is_tax_item-tax_code
*        conditiontype = 'MWAS'
*        _currencyamount = VALUE #(
*          ( currencyrole = '00'
*            currency = iv_currency
**            journalentryitemamount = is_tax_item-amount_in_trans_curr
*            taxamount = is_tax_item-tax_amount
*            taxbaseamount = is_tax_item-tax_base_amount ) ) ) TO lt_tax_items.
*    ENDIF.
*
*    " Build GL items table - copy gl_items directly
*    LOOP AT it_gl_items INTO DATA(ls_gl_item).
*      APPEND VALUE #(
*        glaccount = ls_gl_item-gl_account
*        taxcode = ls_gl_item-taxcode
*        documentitemtext = ls_gl_item-text
*        _currencyamount = VALUE #(
*          ( currencyrole = '00'
*            currency = iv_currency
*            journalentryitemamount = ls_gl_item-amount * -1 ) ) ) TO lt_gl_items_post.
*    ENDLOOP.
*
*    " Build journal entry for AR invoice
*    APPEND INITIAL LINE TO lt_je_deep ASSIGNING FIELD-SYMBOL(<je_deep>).
*    <je_deep>-%cid = lv_cid.
*    <je_deep>-%param = VALUE #(
*      companycode              = iv_company_code
*      documentreferenceid      = lv_ref(16)
*      createdbyuser            = sy-uname
*      businesstransactiontype  = 'RFBU'
*      accountingdocumenttype   = 'DR'
*      documentdate             = iv_document_date
*      postingdate              = iv_posting_date
*      accountingdocumentheadertext = iv_text
*      _aritems = lt_ar_items
*      _taxitems = lt_tax_items
*      _glitems = lt_gl_items_post ).
*
*    " Execute POST action
*    MODIFY ENTITIES OF i_journalentrytp
*      ENTITY journalentry
*      EXECUTE post FROM lt_je_deep
*      FAILED DATA(ls_failed)
*      REPORTED DATA(ls_reported)
*      MAPPED DATA(ls_mapped).
*
*    " Handle result
*    IF ls_failed IS INITIAL.
*      " Commit the posting
*      COMMIT ENTITIES BEGIN
*        RESPONSE OF i_journalentrytp
*        FAILED DATA(lt_commit_failed)
*        REPORTED DATA(lt_commit_reported).
*
*      " Extract document number from mapped data
*      LOOP AT ls_mapped-journalentry ASSIGNING FIELD-SYMBOL(<ls_mapped>).
*        CONVERT KEY OF i_journalentrytp FROM <ls_mapped>-%pid TO DATA(lv_key).
*        rs_result-success = abap_true.
*        rs_result-company_code = lv_key-companycode.
*        rs_result-fiscal_year = lv_key-fiscalyear.
*        rs_result-accounting_doc = lv_key-accountingdocument.
*        rs_result-message = |AR Invoice posted: { lv_key-accountingdocument }|.
*        EXIT.
*      ENDLOOP.
*
*      COMMIT ENTITIES END.
*    ELSE.
*      " Extract and log each error message separately
*      rs_result-success = abap_false.
*      LOOP AT ls_reported-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported>).
*        DATA(lv_error_text) = <ls_reported>-%msg->if_message~get_text( ).
*        IF sy-tabix = 1.
*          " First error - set as main message
*          rs_result-message = lv_error_text.
*        ENDIF.
*        " Log each error separately
*        add_log_message(
*          iv_type = 'E'
*          iv_text = |AR Posting Error: { lv_error_text }| ).
*      ENDLOOP.
*    ENDIF.

  ENDMETHOD.


  METHOD post_ap_invoice.
    " Post AP invoice using I_JOURNALENTRYTP RAP Business Object
*    DATA lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post.
*    DATA ls_je              LIKE LINE OF lt_je_deep.
*    DATA lt_gl_items_post   LIKE ls_je-%param-_glitems.
*    DATA ls_glitem          LIKE LINE OF lt_gl_items_post.
*    DATA lt_ap_items        LIKE ls_je-%param-_apitems.
*    DATA ls_ap_items        LIKE lt_ap_items.
*    DATA ls_glitem_control  LIKE ls_glitem-%control.
*    DATA lv_cid             TYPE abp_behv_cid.
*
*
*    " Generate unique CID
*    TRY.
*        lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
*      CATCH cx_uuid_error.
*        lv_cid = 'AP001'.
*    ENDTRY.
*
*    " Generate unique reference
*    GET TIME STAMP FIELD DATA(lv_timestamp).
*    DATA(lv_ref) = |AP_{ iv_vendor }_{ lv_timestamp }|.
*
*    " Calculate total amount from GL items
*    DATA lv_total_amount TYPE wrbtr.
*    LOOP AT it_gl_items INTO DATA(ls_gl_item).
*      lv_total_amount = lv_total_amount + ls_gl_item-amount.
*    ENDLOOP.
*
*    " Build AP items table (one item per GL line - all credits to vendor)
*    DATA lv_item_no TYPE n LENGTH 3.
*
*    lv_item_no = lv_item_no + 1.
*
*    APPEND VALUE #(
*      glaccountlineitem = |{ lv_item_no WIDTH = 3 ALIGN = RIGHT PAD = '0' }|
*      supplier          = iv_vendor
*      documentitemtext  = ls_gl_item-text
*      assignmentreference = lv_ref(18)
*      _currencyamount   = VALUE #(
*        ( currencyrole = '00'
*          currency = iv_currency
*          journalentryitemamount = lv_total_amount * -1 ) ) ) TO lt_ap_items.
*
*    " Build GL items table (offsetting debits)
*
*    LOOP AT it_gl_items INTO ls_gl_item.
*      lv_item_no = lv_item_no + 1.
*      APPEND VALUE #(
*        "glaccountlineitem = |{ lv_item_no WIDTH = 3 ALIGN = RIGHT PAD = '0' }|
*        glaccount = ls_gl_item-gl_account
*        documentitemtext = ls_gl_item-text
*        _currencyamount = VALUE #(
*          ( currencyrole = '00'
*            currency = iv_currency
*            journalentryitemamount = ls_gl_item-amount ) ) ) TO lt_gl_items_post.
*    ENDLOOP.
*
*    " Build journal entry for AP invoice
*    APPEND INITIAL LINE TO lt_je_deep ASSIGNING FIELD-SYMBOL(<je_deep>).
*    <je_deep>-%cid = lv_cid.
*    <je_deep>-%param = VALUE #(
*      companycode              = iv_company_code
*      documentreferenceid      = lv_ref(16)
*      createdbyuser            = sy-uname
*      businesstransactiontype  = 'RFBU'
*      accountingdocumenttype   = 'KR'
*      documentdate             = iv_document_date
*      postingdate              = iv_posting_date
*      accountingdocumentheadertext = iv_text
*      _apitems = lt_ap_items
*      _glitems = lt_gl_items_post ).
*
*    " Execute POST action
*    MODIFY ENTITIES OF i_journalentrytp
*      ENTITY journalentry
*      EXECUTE post FROM lt_je_deep
*      FAILED DATA(ls_failed)
*      REPORTED DATA(ls_reported)
*      MAPPED DATA(ls_mapped).
*
*    " Handle result
*    IF ls_failed IS INITIAL.
*      " Commit the posting
*      COMMIT ENTITIES BEGIN
*        RESPONSE OF i_journalentrytp
*        FAILED DATA(lt_commit_failed)
*        REPORTED DATA(lt_commit_reported).
*
*      " Extract document number from mapped data
*      LOOP AT ls_mapped-journalentry ASSIGNING FIELD-SYMBOL(<ls_mapped>).
*        CONVERT KEY OF i_journalentrytp FROM <ls_mapped>-%pid TO DATA(lv_key).
*        rs_result-success = abap_true.
*        rs_result-company_code = lv_key-companycode.
*        rs_result-fiscal_year = lv_key-fiscalyear.
*        rs_result-accounting_doc = lv_key-accountingdocument.
*        rs_result-message = |AP Invoice posted: { lv_key-accountingdocument }|.
*        EXIT.
*      ENDLOOP.
*
*      COMMIT ENTITIES END.
*    ELSE.
*      " Extract and log each error message separately
*      rs_result-success = abap_false.
*      LOOP AT ls_reported-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported>).
*        DATA(lv_error_text) = <ls_reported>-%msg->if_message~get_text( ).
*        IF sy-tabix = 1.
*          " First error - set as main message
*          rs_result-message = lv_error_text.
*        ENDIF.
*        " Log each error separately
*        add_log_message(
*          iv_type = 'E'
*          iv_text = |AP Posting Error: { lv_error_text }| ).
*      ENDLOOP.
*    ENDIF.

  ENDMETHOD.


  METHOD initialize_log.

    DATA:lv_ext_id TYPE c LENGTH 100.
    lv_ext_id = iv_external_id.
    " Initialize application log
    TRY.
        mo_log = cl_bali_log=>create_with_header(
          header = cl_bali_header_setter=>create(
            object    = gc_log_object
            subobject = gc_log_subobject
            external_id = lv_ext_id ) )." FUT 1202

      CATCH cx_bali_runtime INTO DATA(lx_runtime).
        " Log initialization failed - continue without logging
    ENDTRY.
  ENDMETHOD.


  METHOD add_log_message.
    " Add message to application log
    CHECK mo_log IS BOUND.

    TRY.
        DATA(lo_msg) = cl_bali_free_text_setter=>create(
          severity = iv_type
          text     = COND #( WHEN iv_text IS NOT INITIAL
                             THEN iv_text
                             ELSE |{ iv_var1 } { iv_var2 } { iv_var3 } { iv_var4 }| ) ).

        mo_log->add_item( lo_msg ).

      CATCH cx_bali_runtime.
        " Message add failed - continue
    ENDTRY.
  ENDMETHOD.


  METHOD save_log.
    " Save application log to database
    CHECK mo_log IS BOUND.

    TRY.
        cl_bali_log_db=>get_instance( )->save_log(
          log                 = mo_log
          assign_to_current_appl_job = abap_true ).

      CATCH cx_bali_runtime.
        " Save failed - log is lost
    ENDTRY.

  ENDMETHOD.


  METHOD create_tracking_entry.
    " ========================================================================
    " Create tracking entry in ZRTR_ALLOC_POST after successful invoice posting
    " ========================================================================
    DATA ls_tracking TYPE zrtr_alloc_post.
    DATA lv_timestamp TYPE timestamp.
    DATA lv_bvorg TYPE bvorg.

    " Generate unique BVORG (Business Transaction ID)
    " Format: [H|R][YYYY][QQ|PPP][Timestamp_last_6]
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_ts_str) = |{ lv_timestamp }|.
    DATA(lv_ts_len) = strlen( lv_ts_str ).
    DATA(lv_offset) = lv_ts_len - 6.
    DATA(lv_ts_suffix) = lv_ts_str+lv_offset(6).

    " Build BVORG based on allocation type
    IF iv_alloc_type = 'H'.
      " Head Office: Format HYYYYQQnnnnnn (e.g., H20240123456)
      lv_bvorg = |H{ iv_invoice_year }{ iv_quarter }{ lv_ts_suffix }|.
    ELSEIF iv_alloc_type = 'R'.
      " ATG Retail: Format RYYYYPPPnnnnnn (e.g., R2024001234567)
      lv_bvorg = |R{ iv_invoice_year }{ iv_period }{ lv_ts_suffix }|.
    ELSE.
      " Unknown type - use generic format
      lv_bvorg = |{ iv_alloc_type }{ iv_invoice_year }{ iv_period }{ lv_ts_suffix }|.
    ENDIF.

    " Populate tracking entry
    ls_tracking-bvorg = lv_bvorg.
    ls_tracking-bukrs_sender = iv_bukrs_sender.
    ls_tracking-belnr_sender = iv_belnr_sender.
    ls_tracking-bukrs_receiver = iv_bukrs_receiver.

    " Managed fields will be auto-populated by framework
    " created_by, created_at, last_changed_by, last_changed_at, local_last_changed_at

    " Insert tracking record
    TRY.
        INSERT zrtr_alloc_post FROM @ls_tracking.
        IF sy-subrc = 0.
          COMMIT WORK AND WAIT.
          add_log_message(
            iv_type = 'S'
            iv_text = |Tracking entry created: BVORG={ lv_bvorg }, Sender={ iv_bukrs_sender }, Doc={ iv_belnr_sender }, Receiver={ iv_bukrs_receiver }| ).
        ELSE.
          add_log_message(
            iv_type = 'W'
            iv_text = |Failed to create tracking entry: BVORG={ lv_bvorg }, RC={ sy-subrc }| ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        add_log_message(
          iv_type = 'E'
          iv_text = |Exception creating tracking entry: { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
