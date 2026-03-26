CLASS zcl_rtr_ap_invoice_processor DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      " ========================================================================
      " Type Definitions for AP Invoice Processing
      " ========================================================================
      " Header Data Structure
      BEGIN OF gty_ap_invoice_header,
        company_code          TYPE bukrs,
        document_date         TYPE bldat,
        posting_date          TYPE budat,
        invoicing_party       TYPE lifnr,
        document_currency     TYPE waers,
        reference_document_no TYPE xblnr1,
        accounting_doc_type   TYPE blart,
        tax_calculated_auto   TYPE abap_bool,
        invoice_gross_amount  TYPE wrbtr,
      END OF gty_ap_invoice_header .
    TYPES:
      " Tax Data Structure
      BEGIN OF gty_ap_invoice_tax,
        document_currency    TYPE waers,
        tax_code             TYPE mwskz,
        amount_in_trans_curr TYPE wrbtr,
        tax_base_amount      TYPE wrbtr,
        tax_amount           TYPE wrbtr,
        taxcountry           TYPE land1,
        condition_type       TYPE kschl,
      END OF gty_ap_invoice_tax .
    TYPES:
      " GL Item Structure
      BEGIN OF gty_ap_invoice_gl_item,
        debit_credit_code            TYPE shkzg,
        document_currency            TYPE waers,
        gl_account                   TYPE hkont,
        supplier_invoice_item_amount TYPE wrbtr,
        profit_center                TYPE prctr,
        item_type                    TYPE c LENGTH 10,  " 'IC_CLEAR' or 'MARKUP'
      END OF gty_ap_invoice_gl_item .
    TYPES:
      " Withholding Tax Data Structure
      BEGIN OF gty_ap_invoice_wht,
        document_currency    TYPE waers,
        withholding_tax_type TYPE witht,
        wht_amount           TYPE wrbtr,
        wht_base_amount      TYPE wrbtr,
        wht_account          TYPE saknr,
        wht_profitcenter     TYPE prctr,
        wht_tax_code         TYPE mwskz,
      END OF gty_ap_invoice_wht .
    TYPES:
      BEGIN OF gty_acdoca,
        bukrs     TYPE bukrs,
        rassc     TYPE rassc,
        racct     TYPE hkont,
        prctr     TYPE prctr,
        hsl       TYPE wrbtr,
        drcrk     TYPE shkzg,
        netdt     TYPE bldat,
        zuonr     TYPE dzuonr,
        belnr     TYPE belnr_d,
        awref     TYPE awref,
        awref_msg TYPE symsgv,
      END OF gty_acdoca .
    TYPES:
      gtt_acdoca        TYPE STANDARD TABLE OF gty_acdoca WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
              " Common scalar types
      gty_percentage TYPE p LENGTH 5 DECIMALS 2 .
    TYPES:
      gty_wht_code   TYPE c LENGTH 10 .
    TYPES:
              " Helper table types
      gty_ap_invoice_gl_items TYPE STANDARD TABLE OF gty_ap_invoice_gl_item WITH DEFAULT KEY .
    TYPES:
      gty_company_codes       TYPE STANDARD TABLE OF bukrs WITH DEFAULT KEY .
    TYPES:
      gty_month               TYPE n LENGTH 2 .
    TYPES:
      BEGIN OF gty_gl_line_item,
        rassc  TYPE rassc,
        bukrs  TYPE bukrs,
        gjahr  TYPE gjahr,
        poper  TYPE poper,
        racct  TYPE hkont,
        drcrk  TYPE shkzg,
        amount TYPE wrbtr,
        prctr  TYPE prctr,
      END OF gty_gl_line_item .
    TYPES:
      gty_gl_line_table TYPE STANDARD TABLE OF gty_gl_line_item WITH DEFAULT KEY .
    TYPES:
      " Complete AP Invoice Structure
      BEGIN OF gty_ap_invoice,
        header   TYPE gty_ap_invoice_header,
        tax_data TYPE gty_ap_invoice_tax,
        gl_items TYPE gty_ap_invoice_gl_items,
        wht_data TYPE gty_ap_invoice_wht,
        rassc    TYPE rassc,  " For grouping
      END OF gty_ap_invoice .
    TYPES:
              " Table Types
      gtt_ap_invoices TYPE STANDARD TABLE OF gty_ap_invoice WITH DEFAULT KEY .
    TYPES:
      " Input Parameters Structure
      BEGIN OF gty_input_params,
        company_codes   TYPE gty_company_codes,
        fiscal_year     TYPE gjahr,
        period_from     TYPE poper,
        period_to       TYPE poper,
        selection_month TYPE gty_month,
        selection_year  TYPE gjahr,
        from_company    TYPE bukrs,
        to_company      TYPE bukrs,
        assignment      TYPE dzuonr,
        wht_tax_type    TYPE witht,
        awref           TYPE awref,
        quarter         TYPE zchar3,
      END OF gty_input_params .
    TYPES:
      BEGIN OF gty_tax_item,
        tax_code             TYPE mwskz,
        amount_in_trans_curr TYPE wrbtr,
        tax_base_amount      TYPE wrbtr,
        tax_amount           TYPE wrbtr,
        taxcountry           TYPE land1,
        condition_type       TYPE kschl,
      END OF gty_tax_item .

    CONSTANTS gc_company_prefix TYPE string VALUE 'IC' ##NO_TEXT.

    " ========================================================================
    " Public Methods
    " ========================================================================
    METHODS process_ap_invoices
      IMPORTING
        !is_input_params      TYPE gty_input_params
      RETURNING
        VALUE(rt_ap_invoices) TYPE gtt_ap_invoices .
    METHODS process_ap_invoices_header
      IMPORTING
        !is_input_params      TYPE gty_input_params
      RETURNING
        VALUE(rt_ap_invoices) TYPE gtt_ap_invoices .
    METHODS get_profit_center
      IMPORTING
        !iv_bukrs       TYPE bukrs
      RETURNING
        VALUE(rv_prctr) TYPE prctr .
  PRIVATE SECTION.

    " ========================================================================
    " Private Methods for Business Logic
    " ========================================================================
    " Tax Code Calculation (B1)
    METHODS get_ar_tax_code
      IMPORTING
        !iv_from_company_code TYPE bukrs DEFAULT '1100'
        !iv_to_company_code   TYPE bukrs
      RETURNING
        VALUE(rv_tax_code)    TYPE mwskz .
    " Markup Percentage Calculation (D1)
    METHODS get_markup_percentage
      IMPORTING
        !iv_from_company_code    TYPE bukrs
        !iv_to_company_code      TYPE bukrs
      RETURNING
        VALUE(rv_markup_percent) TYPE gty_percentage .
    " WHT Code Calculation (E1)
    METHODS get_wht_code
      IMPORTING
        !iv_rassc          TYPE rassc
        !it_acdoca_data    TYPE gtt_acdoca OPTIONAL
      EXPORTING
        !ev_wht_type       TYPE string
        !ev_wht_account    TYPE saknr
      RETURNING
        VALUE(rv_wht_code) TYPE gty_wht_code .
    " WHT Percentage Calculation (F)
    METHODS get_wht_percentage
      IMPORTING
        !iv_wht_code          TYPE gty_wht_code
        !iv_wht_type          TYPE string OPTIONAL
      RETURNING
        VALUE(rv_wht_percent) TYPE gty_percentage .
    " Process GL Account 90000198
    METHODS process_gl_account_198
      IMPORTING
        !is_input_params      TYPE gty_input_params
      RETURNING
        VALUE(rt_ap_invoices) TYPE gtt_ap_invoices .
    " Process GL Account 90000199
    METHODS process_gl_account_199
      IMPORTING
        !is_input_params      TYPE gty_input_params
      RETURNING
        VALUE(rt_ap_invoices) TYPE gtt_ap_invoices .
    " Helper Methods
    METHODS convert_partner_company
      IMPORTING
        !iv_rassc       TYPE rassc
      RETURNING
        VALUE(rv_bukrs) TYPE bukrs .
    METHODS get_last_day_of_month
      IMPORTING
        !iv_year       TYPE gjahr
        !iv_month      TYPE gty_month
      RETURNING
        VALUE(rv_date) TYPE bldat .
    METHODS get_document_currency
      IMPORTING
        !iv_bukrs       TYPE bukrs DEFAULT '1100'
      RETURNING
        VALUE(rv_waers) TYPE waers .
    METHODS calculate_wht_amount
      IMPORTING
        !iv_base_amount      TYPE wrbtr
        !iv_wht_percent      TYPE gty_percentage
      RETURNING
        VALUE(rv_wht_amount) TYPE wrbtr .
    METHODS process_gl_account_header
      IMPORTING
        !is_input_params      TYPE gty_input_params
      RETURNING
        VALUE(rt_ap_invoices) TYPE gtt_ap_invoices .
    METHODS calculate_tax_amount
      IMPORTING
        !iv_tax_code         TYPE mwskz
        !iv_base_amount      TYPE wrbtr
        !iv_taxcountry       TYPE land1 OPTIONAL
        !iv_company          TYPE bukrs
      RETURNING
        VALUE(rv_tax_amount) TYPE wrbtr .
    METHODS get_region_for_company
      IMPORTING
        !iv_bukrs       TYPE bukrs
      RETURNING
        VALUE(rv_land1) TYPE land1 .
    METHODS build_tax_item
      IMPORTING
        !iv_tax_code    TYPE mwskz
        !iv_base_amount TYPE wrbtr
        !iv_taxcountry  TYPE land1
        !iv_tax_amount  TYPE wrbtr
      RETURNING
        VALUE(rs_tax)   TYPE gty_ap_invoice_tax .
ENDCLASS.



CLASS zcl_rtr_ap_invoice_processor IMPLEMENTATION.


  METHOD process_ap_invoices.
    " Main processing method that handles both GL accounts

    DATA lt_invoices_198 TYPE gtt_ap_invoices.
    DATA lt_invoices_199 TYPE gtt_ap_invoices.
    DATA lt_ap_invoices  TYPE gtt_ap_invoices.

    CLEAR lt_ap_invoices.
    " Process GL Account 90000198 records
    lt_invoices_198 = me->process_gl_account_198( is_input_params ).
    APPEND LINES OF lt_invoices_198 TO rt_ap_invoices.

    " Process GL Account 90000199 records
    lt_invoices_199 = me->process_gl_account_199( is_input_params ).
*    APPEND LINES OF lt_invoices_199 TO rt_ap_invoices.

*    LOOP AT lt_invoices_198 INTO DATA(ls_invoices_198).
*      APPEND ls_invoices_198-tax_data TO lt_ap_invoices-tax_data.
*      APPEND ls_invoices_198-gl_items TO lt_ap_invoices-gl_items.
*      APPEND ls_invoices_198-wht_data TO lt_ap_invoices-wht_data.
**
**      APPEND ls_invoices_198-tax_data TO lt_ap_invoices-tax_data.
**      APPEND ls_invoices_198-gl_items TO lt_ap_invoices-gl_items.
**      APPEND ls_invoices_198-wht_data TO lt_ap_invoices-wht_data.
*    ENDLOOP.
*
*    LOOP AT lt_invoices_199 INTO DATA(ls_invoices_199).
*      APPEND ls_invoices_199-tax_data TO lt_ap_invoices-tax_data.
*      APPEND ls_invoices_199-gl_items TO lt_ap_invoices-gl_items.
*      APPEND ls_invoices_199-wht_data TO lt_ap_invoices-wht_data.
*    ENDLOOP.
*
*    APPEND ls_invoices_198-header TO lt_ap_invoices-header.
**    APPEND lt_ap_invoices TO rt_ap_invoices.
*    rt_ap_invoices = lt_ap_invoices.

*    LOOP AT rt_ap_invoices INTO DATA(ls_ap_invoices).
*      LOOP AT lt_invoices_199 INTO DATA(ls_invoices_199).
*        MOVE-CORRESPONDING ls_invoices_199-tax_data TO ls_ap_invoices-tax_data.
*        MOVE-CORRESPONDING ls_invoices_199-gl_items TO ls_ap_invoices-gl_items.
*        MOVE-CORRESPONDING ls_invoices_199-wht_data TO ls_ap_invoices-wht_data.
*      ENDLOOP.
*    ENDLOOP.

    LOOP AT lt_invoices_199 INTO DATA(ls_invoices_199).
      IF NOT ls_invoices_199-gl_items IS INITIAL.
        READ TABLE rt_ap_invoices ASSIGNING FIELD-SYMBOL(<lf_s_ap_invoices>) INDEX 1.
        IF sy-subrc EQ 0 AND <lf_s_ap_invoices> IS ASSIGNED.
          APPEND LINES OF ls_invoices_199-gl_items TO <lf_s_ap_invoices>-gl_items.
*          MODIFY rt_ap_invoices FROM ls_ap_invoices TRANSPORTING gl_items.
        ENDIF.
      ENDIF.
      CLEAR ls_invoices_199.
    ENDLOOP.

  ENDMETHOD.


  METHOD process_gl_account_198.
    DATA lt_gl_lines       TYPE gty_gl_line_table.
    DATA lt_company_codes  TYPE gty_company_codes.
    DATA ls_gl_line        TYPE gty_gl_line_item.
    DATA lt_rassc_groups   TYPE SORTED TABLE OF rassc WITH UNIQUE DEFAULT KEY.
    DATA lv_rassc          TYPE rassc.
    DATA lt_current_rassc  TYPE gty_gl_line_table.
    DATA ls_ap_invoice     TYPE gty_ap_invoice.
    DATA lt_prctr_groups   TYPE SORTED TABLE OF prctr WITH UNIQUE DEFAULT KEY.
    DATA lv_prctr          TYPE prctr.
    DATA lv_prctr_amount   TYPE wrbtr.
    DATA lv_drcrk          TYPE shkzg.
    DATA lv_total_amount   TYPE wrbtr.
    DATA lv_markup_percent TYPE gty_percentage.
    DATA lv_markup_amount  TYPE wrbtr.
    DATA lv_wht_code       TYPE gty_wht_code.
    DATA lv_wht_percent    TYPE gty_percentage.
    DATA lv_wht_amount     TYPE wrbtr.
    DATA ls_first_record   TYPE gty_gl_line_item.
    DATA lv_partner_company TYPE bukrs.

    lt_company_codes = is_input_params-company_codes.

    IF lt_company_codes IS INITIAL.
      RETURN.
    ENDIF.

    SORT lt_company_codes.
    DELETE ADJACENT DUPLICATES FROM lt_company_codes.

    SELECT partnercompany            AS rassc,
           companycode               AS bukrs,
           fiscalyear                AS gjahr,
           fiscalperiod              AS poper,
           glaccount                 AS racct,
           debitcreditcode           AS drcrk,
           amountintransactioncurrency AS amount,
           profitcenter              AS prctr
      FROM i_glaccountlineitem WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @lt_company_codes
      WHERE companycode = @lt_company_codes-table_line
        AND fiscalyear = @is_input_params-fiscal_year
        AND fiscalperiod BETWEEN @is_input_params-period_from AND @is_input_params-period_to
        AND glaccount = '0090000198'
        AND ledger = '0L'
        AND referencedocument EQ @is_input_params-awref
        AND businesstransactiontype = 'ACAC'
        AND reversalreferencedocument IS INITIAL
      INTO TABLE @lt_gl_lines.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DELETE lt_gl_lines WHERE rassc IS INITIAL.

    LOOP AT lt_gl_lines INTO ls_gl_line.
      INSERT ls_gl_line-rassc INTO TABLE lt_rassc_groups.
    ENDLOOP.

    LOOP AT lt_rassc_groups INTO lv_rassc.
      CLEAR lt_current_rassc.
      LOOP AT lt_gl_lines INTO ls_gl_line WHERE rassc = lv_rassc.
        APPEND ls_gl_line TO lt_current_rassc.
      ENDLOOP.

      IF lt_current_rassc IS INITIAL.
        CONTINUE.
      ENDIF.

      READ TABLE lt_current_rassc INTO ls_first_record INDEX 1.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CLEAR ls_ap_invoice.
      ls_ap_invoice-rassc = lv_rassc.

      lv_partner_company = me->convert_partner_company( lv_rassc ).

      ls_ap_invoice-header-company_code = lv_partner_company.
      ls_ap_invoice-header-document_date = me->get_last_day_of_month(
        iv_year  = is_input_params-selection_year
        iv_month = is_input_params-selection_month ).
      ls_ap_invoice-header-posting_date = ls_ap_invoice-header-document_date.
*      ls_ap_invoice-header-invoicing_party = |IC{ ls_first_record-bukrs }|.
      DATA(lv_party) = lv_rassc.
      SHIFT lv_party LEFT DELETING LEADING '0'.
      ls_ap_invoice-header-invoicing_party = |IC{ lv_party }|.
      ls_ap_invoice-header-document_currency = me->get_document_currency( lv_partner_company ).
      ls_ap_invoice-header-reference_document_no = |Retail allocation-{ is_input_params-selection_month }-{ is_input_params-selection_year }|.
      ls_ap_invoice-header-accounting_doc_type = 'KR'.
      ls_ap_invoice-header-tax_calculated_auto = abap_true.

      ls_ap_invoice-tax_data-document_currency = ls_ap_invoice-header-document_currency.
      ls_ap_invoice-tax_data-tax_code = me->get_ar_tax_code(
        iv_from_company_code = lv_partner_company
        iv_to_company_code   = ls_first_record-bukrs ).

      CLEAR lt_prctr_groups.
      LOOP AT lt_current_rassc INTO ls_gl_line.
        INSERT ls_gl_line-prctr INTO TABLE lt_prctr_groups.
      ENDLOOP.

      IF lt_prctr_groups IS INITIAL.
        CONTINUE.
      ENDIF.

      CLEAR lv_total_amount.

      LOOP AT lt_prctr_groups INTO lv_prctr.
        CLEAR lv_prctr_amount.
        CLEAR lv_drcrk.

        LOOP AT lt_current_rassc INTO ls_gl_line WHERE prctr = lv_prctr.
          lv_prctr_amount = lv_prctr_amount + ls_gl_line-amount.
          IF lv_drcrk IS INITIAL.
            lv_drcrk = ls_gl_line-drcrk.
          ENDIF.
        ENDLOOP.

        IF lv_prctr_amount IS INITIAL.
          CONTINUE.
        ENDIF.

        IF lv_drcrk = 'S'.
          lv_drcrk = 'H'.
        ELSE.
          lv_drcrk = 'S'.
        ENDIF.

        APPEND VALUE gty_ap_invoice_gl_item(
          debit_credit_code            = lv_drcrk
          document_currency            = ls_ap_invoice-header-document_currency
          gl_account                   = '0090000198'
          supplier_invoice_item_amount = lv_prctr_amount
          profit_center                = lv_prctr
          item_type                    = 'IC_CLEAR'
        ) TO ls_ap_invoice-gl_items.

        lv_total_amount = lv_total_amount + lv_prctr_amount.

        lv_markup_percent = me->get_markup_percentage(
          iv_from_company_code = ls_first_record-bukrs
          iv_to_company_code   = lv_partner_company ).

        lv_markup_amount = lv_prctr_amount * lv_markup_percent / 100.

        IF lv_markup_amount <> 0.
          APPEND VALUE gty_ap_invoice_gl_item(
            debit_credit_code            = 'S'
            document_currency            = ls_ap_invoice-header-document_currency
            gl_account                   = '0080010004'
            supplier_invoice_item_amount = lv_markup_amount
            profit_center                = lv_prctr
            item_type                    = 'MARKUP'
          ) TO ls_ap_invoice-gl_items.

          lv_total_amount = lv_total_amount + lv_markup_amount.
        ENDIF.
      ENDLOOP.

      DATA: lv_wht_type    TYPE string,
            lv_wht_account TYPE saknr.

*      lv_wht_code = me->get_wht_code( lv_rassc ).
      lv_wht_code = me->get_wht_code( EXPORTING iv_rassc = CONV #( ls_first_record-bukrs )
*                                                it_acdoca_data = CONV #( lt_gl_lines )
                                      IMPORTING ev_wht_type = lv_wht_type
                                                ev_wht_account = lv_wht_account ).

      lv_wht_percent = me->get_wht_percentage( iv_wht_code = lv_wht_code
                                               iv_wht_type = lv_wht_type  ).

*      lv_wht_percent = me->get_wht_percentage( lv_wht_code ).
      lv_wht_amount = me->calculate_wht_amount(
        iv_base_amount = lv_total_amount
        iv_wht_percent = lv_wht_percent ).

      ls_ap_invoice-wht_data-document_currency = ls_ap_invoice-header-document_currency.
*      ls_ap_invoice-wht_data-withholding_tax_type = 'PH'.
      ls_ap_invoice-wht_data-withholding_tax_type = lv_wht_type.
      ls_ap_invoice-wht_data-wht_amount = lv_wht_amount.
      ls_ap_invoice-wht_data-wht_base_amount = lv_total_amount.
*      ls_ap_invoice-wht_data-wht_account = lv_wht_account.
      ls_ap_invoice-wht_data-wht_account = '0080010004'.
      ls_ap_invoice-wht_data-wht_profitcenter = lv_prctr.

      ls_ap_invoice-header-invoice_gross_amount = lv_total_amount - lv_wht_amount.

      APPEND ls_ap_invoice TO rt_ap_invoices.
    ENDLOOP.

  ENDMETHOD.


  METHOD process_gl_account_199.
    DATA lt_gl_lines       TYPE gty_gl_line_table.
    DATA lt_company_codes  TYPE gty_company_codes.
    DATA ls_gl_line        TYPE gty_gl_line_item.
    DATA lt_rassc_groups   TYPE SORTED TABLE OF rassc WITH UNIQUE DEFAULT KEY.
    DATA lv_rassc          TYPE rassc.
    DATA lt_current_rassc  TYPE gty_gl_line_table.
    DATA ls_ap_invoice     TYPE gty_ap_invoice.
    DATA lt_prctr_groups   TYPE SORTED TABLE OF prctr WITH UNIQUE DEFAULT KEY.
    DATA lv_prctr          TYPE prctr.
    DATA lv_prctr_amount   TYPE wrbtr.
    DATA lv_drcrk          TYPE shkzg.
    DATA lv_total_amount   TYPE wrbtr.
    DATA lv_wht_code       TYPE gty_wht_code.
    DATA lv_wht_percent    TYPE gty_percentage.
    DATA lv_wht_amount     TYPE wrbtr.
    DATA ls_first_record   TYPE gty_gl_line_item.
    DATA lv_partner_company TYPE bukrs.

    lt_company_codes = is_input_params-company_codes.

    IF lt_company_codes IS INITIAL.
      RETURN.
    ENDIF.

    SORT lt_company_codes.
    DELETE ADJACENT DUPLICATES FROM lt_company_codes.

    SELECT partnercompany            AS rassc,
           companycode               AS bukrs,
           fiscalyear                AS gjahr,
           fiscalperiod              AS poper,
           glaccount                 AS racct,
           debitcreditcode           AS drcrk,
           amountintransactioncurrency AS amount,
           profitcenter              AS prctr
      FROM i_glaccountlineitem WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @lt_company_codes
      WHERE companycode = @lt_company_codes-table_line
        AND fiscalyear = @is_input_params-fiscal_year
        AND fiscalperiod BETWEEN @is_input_params-period_from AND @is_input_params-period_to
        AND glaccount = '0090000199'
        AND ledger = '0L'
        AND businesstransactiontype = 'ACAC'
        AND referencedocument EQ @is_input_params-awref
        AND reversalreferencedocument IS INITIAL
*        AND partnercompany IS NOT INITIAL
      INTO TABLE @lt_gl_lines.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    DELETE lt_gl_lines WHERE rassc IS INITIAL.

    LOOP AT lt_gl_lines INTO ls_gl_line.
      INSERT ls_gl_line-rassc INTO TABLE lt_rassc_groups.
    ENDLOOP.

    LOOP AT lt_rassc_groups INTO lv_rassc.
      CLEAR lt_current_rassc.
      LOOP AT lt_gl_lines INTO ls_gl_line WHERE rassc = lv_rassc.
        APPEND ls_gl_line TO lt_current_rassc.
      ENDLOOP.

      IF lt_current_rassc IS INITIAL.
        CONTINUE.
      ENDIF.

      READ TABLE lt_current_rassc INTO ls_first_record INDEX 1.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CLEAR ls_ap_invoice.
      ls_ap_invoice-rassc = lv_rassc.

      lv_partner_company = me->convert_partner_company( lv_rassc ).

      ls_ap_invoice-header-company_code = lv_partner_company.
      ls_ap_invoice-header-document_date = me->get_last_day_of_month(
        iv_year  = is_input_params-selection_year
        iv_month = is_input_params-selection_month ).
      ls_ap_invoice-header-posting_date = ls_ap_invoice-header-document_date.
*      ls_ap_invoice-header-invoicing_party = |IC{ ls_first_record-bukrs }|.
      DATA(lv_party) = lv_rassc.
      SHIFT lv_party LEFT DELETING LEADING '0'.
      ls_ap_invoice-header-invoicing_party = |IC{ lv_party }|.
      ls_ap_invoice-header-document_currency = me->get_document_currency( lv_partner_company ).
      ls_ap_invoice-header-reference_document_no = |Retail allocation-{ is_input_params-selection_month }-{ is_input_params-selection_year }|.
      ls_ap_invoice-header-accounting_doc_type = 'KR'.
      ls_ap_invoice-header-tax_calculated_auto = abap_true.

      ls_ap_invoice-tax_data-document_currency = ls_ap_invoice-header-document_currency.
      ls_ap_invoice-tax_data-tax_code = me->get_ar_tax_code(
        iv_from_company_code = CONV #( lv_party ) "'1100'
        iv_to_company_code   = lv_partner_company ).

      CLEAR lt_prctr_groups.
      LOOP AT lt_current_rassc INTO ls_gl_line.
        INSERT ls_gl_line-prctr INTO TABLE lt_prctr_groups.
      ENDLOOP.

      IF lt_prctr_groups IS INITIAL.
        CONTINUE.
      ENDIF.

      CLEAR lv_total_amount.

      LOOP AT lt_prctr_groups INTO lv_prctr.
        CLEAR lv_prctr_amount.
        CLEAR lv_drcrk.

        LOOP AT lt_current_rassc INTO ls_gl_line WHERE prctr = lv_prctr.
          lv_prctr_amount = lv_prctr_amount + ls_gl_line-amount.
          IF lv_drcrk IS INITIAL.
            lv_drcrk = ls_gl_line-drcrk.
          ENDIF.
        ENDLOOP.

        IF lv_prctr_amount IS INITIAL.
          CONTINUE.
        ENDIF.

        IF lv_drcrk = 'S'.
          lv_drcrk = 'H'.
        ELSE.
          lv_drcrk = 'S'.
        ENDIF.

        APPEND VALUE gty_ap_invoice_gl_item(
          debit_credit_code            = lv_drcrk
          document_currency            = ls_ap_invoice-header-document_currency
          gl_account                   = '0090000199'
          supplier_invoice_item_amount = lv_prctr_amount
          profit_center                = lv_prctr
          item_type                    = 'IC_CLEAR'
        ) TO ls_ap_invoice-gl_items.

        lv_total_amount = lv_total_amount + lv_prctr_amount.
      ENDLOOP.

      DATA: lv_wht_type    TYPE string,
            lv_wht_account TYPE saknr.

*      lv_wht_code = me->get_wht_code( lv_rassc ).
      lv_wht_code = me->get_wht_code( EXPORTING iv_rassc = CONV #( ls_first_record-bukrs )
*                                                it_acdoca_data = CONV #( lt_gl_lines )
                                      IMPORTING ev_wht_type = lv_wht_type
                                                ev_wht_account = lv_wht_account ).

      lv_wht_percent = me->get_wht_percentage( iv_wht_code = lv_wht_code
                                               iv_wht_type = lv_wht_type  ).

*      lv_wht_percent = me->get_wht_percentage( lv_wht_code ).
      lv_wht_amount = me->calculate_wht_amount(
        iv_base_amount = lv_total_amount
        iv_wht_percent = lv_wht_percent ).

      ls_ap_invoice-wht_data-document_currency = ls_ap_invoice-header-document_currency.
*      ls_ap_invoice-wht_data-withholding_tax_type = 'PH'.
      ls_ap_invoice-wht_data-withholding_tax_type = lv_wht_type.
      ls_ap_invoice-wht_data-wht_amount = lv_wht_amount.
      ls_ap_invoice-wht_data-wht_base_amount = lv_total_amount.
*      ls_ap_invoice-wht_data-wht_account = lv_wht_account.
      ls_ap_invoice-wht_data-wht_account = '0080010004'.
      ls_ap_invoice-wht_data-wht_profitcenter = lv_prctr.

      ls_ap_invoice-header-invoice_gross_amount = lv_total_amount - lv_wht_amount.

      APPEND ls_ap_invoice TO rt_ap_invoices.
    ENDLOOP.

  ENDMETHOD.


  METHOD get_ar_tax_code.
    " ========================================================================
    " Calculate AR Tax Code (B1)
    " AR Tax code = z_i_ppm_cross_company_tax_cfg-output_tax
    " where fromCompanyCode = 1100 and toCompanyCode = ACDOCA-RASSC
    " ========================================================================

*    SELECT SINGLE outputtaxcode
    SELECT SINGLE inputtaxcode
      FROM z_i_ppm_cross_company_tax_cfg
      WHERE fromcompanycode = @iv_from_company_code
        AND tocompanycode   = @iv_to_company_code
      INTO @rv_tax_code.
    IF sy-subrc <> 0.
      " Default tax code if not found
      rv_tax_code = 'VS'.
    ENDIF.

  ENDMETHOD.


  METHOD get_markup_percentage.
    " ========================================================================
    " Calculate Markup Percentage (D1)
    " Select markup percentage from z_i_ppm_regional_markup_rates
    " based on FromRegion and ToRegion with date validation
    " ========================================================================

    DATA lv_from_region TYPE land1.
    DATA lv_to_region   TYPE land1.
    DATA lv_markup_temp TYPE gty_percentage.
    DATA lv_today       TYPE d.
    DATA: lv_cit_group1 TYPE string,
          lv_cit_group2 TYPE string.

    lv_today = cl_abap_context_info=>get_system_date( ).



    SELECT SINGLE citgroup
      FROM z_i_ppm_company_cit_mapping
      WHERE companycode = @iv_from_company_code
      INTO @lv_cit_group1.

    IF sy-subrc = 0.
      SELECT SINGLE citgroup
        FROM z_i_ppm_company_cit_mapping
        WHERE companycode = @iv_to_company_code
        INTO @lv_cit_group2.

      IF sy-subrc = 0 AND lv_cit_group1 <> lv_cit_group2.

        " Get From Region (T001-LAND1 where T001-BUKRS = ACDOCA-BUKRS)
        SELECT SINGLE country
          FROM i_companycode
          WHERE companycode = @iv_from_company_code
          INTO @lv_from_region.                           "#EC CI_SUBRC

        " Get To Region (T001-LAND1 where T001-BUKRS = ACDOCA-RASSC)
        SELECT SINGLE country
          FROM i_companycode
          WHERE companycode = @iv_to_company_code
          INTO @lv_to_region.                             "#EC CI_SUBRC

        " Get markup percent with date validation
        SELECT SINGLE markuppercentage
          FROM z_i_ppm_regional_markup_rates AS markup
          WHERE markup~fromregion = @lv_from_region
            AND markup~toregion   = @lv_to_region
            AND @lv_today BETWEEN markup~validfromdate AND markup~validtodate
          INTO @lv_markup_temp.                           "#EC CI_SUBRC

        IF sy-subrc = 0 AND lv_markup_temp IS NOT INITIAL.
          rv_markup_percent = lv_markup_temp.
        ELSE.
          " Default markup percentage if not found
*      rv_markup_percent = CONV gty_percentage( '2.50' ).
        ENDIF.

      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD get_wht_code.
    " ========================================================================
    " Get Withholding Tax Code (E1)
    " Fetch LAND1 from KNA1 where KNA1-LIFNR = "IC"&&ACDOCA-RASSC
    " Select WHT code from z_i_ppm_country_wht_config
    " ========================================================================

    DATA lv_vendor_id  TYPE lifnr.
    DATA lv_country TYPE land1.
    DATA lv_partner_company TYPE bukrs.

    IF it_acdoca_data IS NOT INITIAL.
      RETURN.
    ENDIF.

    CLEAR rv_wht_code.
    lv_partner_company = me->convert_partner_company( iv_rassc ).

    IF lv_partner_company IS INITIAL.
      RETURN.
    ENDIF.

    lv_vendor_id = |{ gc_company_prefix }{ lv_partner_company }|.

    SELECT SINGLE country
      FROM i_supplier WITH PRIVILEGED ACCESS
      WHERE supplier = @lv_vendor_id
      INTO @lv_country.
    IF sy-subrc = 0 AND lv_country IS NOT INITIAL.
      IF it_acdoca_data IS NOT INITIAL.
        RETURN.
      ENDIF.



      " Fetch journal entry records from I_GLAccountLineItem based on year and GL accounts
      SELECT companycode                 AS bukrs,
             partnercompany              AS rassc,
             accountingdocument          AS belnr,
             glaccount                   AS racct,
             profitcenter                AS prctr,
             amountintransactioncurrency AS hsl,
             debitcreditcode             AS drcrk,
             postingdate                 AS netdt,
             assignmentreference         AS zuonr
        FROM i_glaccountlineitem WITH PRIVILEGED ACCESS
        FOR ALL ENTRIES IN @it_acdoca_data
        WHERE glaccount  NOT IN ( '0090000198', '0090000199' )
          AND companycode EQ @it_acdoca_data-bukrs
          AND accountingdocument EQ @it_acdoca_data-belnr
          AND ledger EQ '0L'
          AND sourceledger EQ '0L'
        INTO TABLE @DATA(lt_acdoca_data).     "#EC CI_FAE_LINES_ENSURED
      IF sy-subrc EQ 0.
        SELECT account, withholdingtaxtype, withholdingtaxcode
          FROM z_i_ppm_country_wht_config
          FOR ALL ENTRIES IN @lt_acdoca_data
          WHERE country EQ @lv_country
            AND account EQ @lt_acdoca_data-racct
          INTO TABLE @DATA(lt_wht_code).
        IF sy-subrc EQ 0.
          rv_wht_code    = VALUE #( lt_wht_code[ 1 ]-withholdingtaxcode OPTIONAL ).
          ev_wht_type    = VALUE #( lt_wht_code[ 1 ]-withholdingtaxtype OPTIONAL ).
          ev_wht_account = VALUE #( lt_wht_code[ 1 ]-account OPTIONAL ).
        ENDIF.
      ENDIF.
    ENDIF.

*    CLEAR rv_wht_code.
*    lv_partner_company = me->convert_partner_company( iv_rassc ).
*
*    IF lv_partner_company IS INITIAL.
**      rv_wht_code = 'PH01'.
*      RETURN.
*    ENDIF.
*
*    " Build vendor number: "IC" + 4-char partner company code
*    CONCATENATE 'IC' lv_partner_company INTO lv_vendor.
*
*    " Get country from customer/vendor master
*    SELECT SINGLE country
*      FROM i_supplier
*      WHERE supplier = @lv_vendor
*      INTO @lv_country.
*
*    " Get WHT code based on country
*    SELECT SINGLE withholdingtaxcode
*      FROM z_i_ppm_country_wht_config
*      WHERE country = @lv_country
*      INTO @rv_wht_code.
*
*    IF sy-subrc <> 0.
*      " Default WHT code if not found
**      rv_wht_code = 'PH01'.
*      CLEAR rv_wht_code.
*    ENDIF.

  ENDMETHOD.


  METHOD get_wht_percentage.
    " ========================================================================
    " Calculate WHT Percentage (F)
    " Pass WHT code and WITHT='PH' to table T059Z and get QSATZ
    " ========================================================================

    " Note: T059Z is deprecated in S/4HANA, using alternative approach
    " In S/4HANA, WHT rates are typically stored in custom configuration tables
    " or retrieved via standard APIs

*    " For now, using a simple mapping - in real implementation,
*    " this should use the appropriate S/4HANA-compatible table/CDS view
*    CASE iv_wht_code.
*      WHEN 'PH01'.
*        rv_wht_percent = CONV gty_percentage( '10.00' ).
*      WHEN 'PH02'.
*        rv_wht_percent = CONV gty_percentage( '15.00' ).
*      WHEN 'PH03'.
*        rv_wht_percent = CONV gty_percentage( '20.00' ).
*      WHEN OTHERS.
*        rv_wht_percent = CONV gty_percentage( '10.00' ).  " Default
*    ENDCASE.

    CLEAR rv_wht_percent.
    SELECT SINGLE withholdingtaxpercent
      FROM i_extendedwhldgtaxcode
*      WHERE withholdingtaxtype = @c_witht_type
      WHERE withholdingtaxtype = @iv_wht_type
        AND withholdingtaxcode = @iv_wht_code
      INTO @DATA(lv_wht_pct).
    IF sy-subrc EQ 0.
      rv_wht_percent = CONV #( lv_wht_pct ).
    ENDIF.

  ENDMETHOD.


  METHOD get_last_day_of_month.
    " ========================================================================
    " Calculate last day of given month and year
    " ========================================================================

    DATA: lv_month_str TYPE string,
          lv_day       TYPE i.

    " Format month with leading zero
    lv_month_str = |{ iv_month WIDTH = 2 PAD = '0' }|.

    " Calculate last day based on month
    CASE iv_month.
      WHEN '02'.
        " February - simplified logic (no leap year calculation)
        lv_day = 28.
      WHEN '04' OR '06' OR '09' OR '11'.
        " April, June, September, November
        lv_day = 30.
      WHEN OTHERS.
        " All other months
        lv_day = 31.
    ENDCASE.

    " Construct date
    rv_date = |{ iv_year }{ lv_month_str }{ lv_day WIDTH = 2 PAD = '0' }|.

  ENDMETHOD.


  METHOD get_document_currency.
    " ========================================================================
    " Get document currency from company code
    " T001-WAERS where T001-BUKRS = input company code
    " ========================================================================

    SELECT SINGLE currency
      FROM i_companycode
      WHERE companycode = @iv_bukrs
      INTO @rv_waers.

    IF sy-subrc <> 0.
      " Default currency if not found
      rv_waers = 'USD'.
    ENDIF.

  ENDMETHOD.


  METHOD calculate_wht_amount.
    " ========================================================================
    " Calculate withholding tax amount
    " AmountInTransactionCurrency * WHT %
    " ========================================================================

    rv_wht_amount = iv_base_amount * iv_wht_percent / 100.

  ENDMETHOD.


  METHOD convert_partner_company.
    " ========================================================================
    " Convert 6-character partner company (RASSC) to 4-character company code (BUKRS)
    " ========================================================================

    rv_bukrs = ''.

    IF iv_rassc IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_rassc_string) = CONV string( iv_rassc ).
    DATA(lv_length) = strlen( lv_rassc_string ).

    IF lv_length <= 4.
      rv_bukrs = iv_rassc.
      RETURN.
    ENDIF.

    DATA(lv_offset) = lv_length - 4.
    rv_bukrs = lv_rassc_string+lv_offset(4).
  ENDMETHOD.


  METHOD build_tax_item.

    rs_tax-tax_code = iv_tax_code.
*    rs_tax-amount_in_trans_curr = iv_base_amount + iv_tax_amount.
    rs_tax-tax_base_amount = iv_base_amount.
    rs_tax-tax_amount = iv_tax_amount.
    rs_tax-taxcountry = iv_taxcountry.

  ENDMETHOD.


  METHOD calculate_tax_amount.

    CLEAR rv_tax_amount.

    IF iv_taxcountry IS INITIAL.
      SELECT SINGLE country
        FROM i_companycode
        WHERE companycode = @iv_company
        INTO @DATA(lv_country).
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDIF.

    CLEAR rv_tax_amount.
    SELECT SINGLE kbetr
      FROM z_i_tax_classification
      WHERE kappl EQ 'TX'
        AND kschl EQ 'MWVS'
        AND aland EQ @lv_country
        AND mwskz EQ @iv_tax_code
      INTO @DATA(lv_tax).
    IF sy-subrc EQ 0.
      rv_tax_amount = iv_base_amount * ( lv_tax / 10 ).
      rv_tax_amount = rv_tax_amount / 100.
    ENDIF.

  ENDMETHOD.


  METHOD get_profit_center.

    CLEAR rv_prctr.
    SELECT SINGLE profitcenter
      FROM z_i_ppm_hoca_partner_cc
      WHERE partnercompanycode EQ @iv_bukrs
      INTO @rv_prctr.                                     "#EC CI_SUBRC

  ENDMETHOD.


  METHOD get_region_for_company.
    SELECT SINGLE country
      FROM i_companycode
      WHERE companycode = @iv_bukrs
      INTO @rv_land1.

    IF sy-subrc <> 0.
      CLEAR rv_land1.
    ENDIF.
  ENDMETHOD.


  METHOD process_ap_invoices_header.
    " Main processing method that handles both GL accounts

    DATA lt_invoices_198 TYPE gtt_ap_invoices.
    DATA lt_invoices_199 TYPE gtt_ap_invoices.

    " Process GL Account 90000198 records
    lt_invoices_198 = me->process_gl_account_header( is_input_params ).
    APPEND LINES OF lt_invoices_198 TO rt_ap_invoices.

*    " Process GL Account 90000199 records
*    lt_invoices_199 = me->process_gl_account_199( is_input_params ).
*    APPEND LINES OF lt_invoices_199 TO rt_ap_invoices.

  ENDMETHOD.


  METHOD process_gl_account_header.
    DATA lt_gl_lines       TYPE gty_gl_line_table.
    DATA lt_company_codes  TYPE gty_company_codes.
    DATA ls_gl_line        TYPE gty_gl_line_item.
    DATA lt_rassc_groups   TYPE SORTED TABLE OF rassc WITH UNIQUE DEFAULT KEY.
    DATA lv_rassc          TYPE rassc.
    DATA lt_current_rassc  TYPE gty_gl_line_table.
    DATA ls_ap_invoice     TYPE gty_ap_invoice.
    DATA lt_prctr_groups   TYPE SORTED TABLE OF prctr WITH UNIQUE DEFAULT KEY.
    DATA lv_prctr          TYPE prctr.
    DATA lv_prctr_amount   TYPE wrbtr.
    DATA lv_drcrk          TYPE shkzg.
    DATA lv_total_amount   TYPE wrbtr.
    DATA lv_markup_percent TYPE gty_percentage.
    DATA lv_markup_amount  TYPE wrbtr.
    DATA lv_wht_code       TYPE gty_wht_code.
    DATA lv_wht_percent    TYPE gty_percentage.
    DATA lv_wht_amount     TYPE wrbtr.
    DATA ls_first_record   TYPE gty_gl_line_item.
    DATA lv_partner_company TYPE bukrs.
    DATA lv_company TYPE rassc.
    DATA ls_tax_line TYPE gty_ap_invoice.
    DATA lt_tax_lines TYPE gtt_ap_invoices.

    lt_company_codes = is_input_params-company_codes.

    IF lt_company_codes IS INITIAL.
      RETURN.
    ENDIF.

    SORT lt_company_codes.
    DELETE ADJACENT DUPLICATES FROM lt_company_codes.

    lv_company = '00' && is_input_params-to_company.


    IF NOT is_input_params-quarter IS INITIAL.
      DATA(lo_validator) = NEW zcl_rtr_invoice_validator( ).
      lo_validator->calculate_period_range( EXPORTING iv_quarter = CONV #( is_input_params-quarter )
                                                      iv_period  = space
                                            IMPORTING ev_poper_low  = DATA(lv_poper_low)
                                                      ev_poper_high = DATA(lv_poper_high) ).
    ENDIF.

    CLEAR lt_gl_lines.
    SELECT partnercompany              AS rassc,
           companycode                 AS bukrs,
           fiscalyear                  AS gjahr,
           fiscalperiod                AS poper,
           glaccount                   AS racct,
           debitcreditcode             AS drcrk,
           amountintransactioncurrency AS amount,
           profitcenter                AS prctr
      FROM i_glaccountlineitem WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @lt_company_codes
      WHERE companycode EQ @lt_company_codes-table_line
        AND fiscalyear  EQ @is_input_params-fiscal_year
*        AND fiscalperiod BETWEEN @is_input_params-period_from AND @is_input_params-period_to
        AND fiscalperiod BETWEEN @lv_poper_low AND @lv_poper_high
        AND glaccount EQ '0025540002'
        AND ledger    EQ '0L'
        AND glbusinesstransactiontype EQ 'RFBU'
        AND assignmentreference EQ @is_input_params-assignment
*        AND partnercompany EQ @lv_company
*        AND partnercompany IS NOT INITIAL
        AND reversalreferencedocument IS INITIAL
      INTO TABLE @lt_gl_lines.  "#EC CI_SUBRC "#EC CI_FAE_LINES_ENSURED

    IF lt_gl_lines IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT lt_gl_lines ASSIGNING FIELD-SYMBOL(<lf_s_gl_lines>).
      <lf_s_gl_lines>-rassc = '00' && is_input_params-from_company.
    ENDLOOP.

    DELETE lt_gl_lines WHERE rassc IS INITIAL.

    LOOP AT lt_gl_lines INTO ls_gl_line.
      INSERT ls_gl_line-rassc INTO TABLE lt_rassc_groups.
    ENDLOOP.

    LOOP AT lt_rassc_groups INTO lv_rassc.
      CLEAR lt_current_rassc.
      LOOP AT lt_gl_lines INTO ls_gl_line WHERE rassc = lv_rassc.
        APPEND ls_gl_line TO lt_current_rassc.
      ENDLOOP.

      IF lt_current_rassc IS INITIAL.
        CONTINUE.
      ENDIF.

      READ TABLE lt_current_rassc INTO ls_first_record INDEX 1.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CLEAR ls_ap_invoice.
      ls_ap_invoice-rassc = lv_rassc.

      lv_partner_company = me->convert_partner_company( lv_rassc ).

*      ls_ap_invoice-header-company_code = lv_partner_company.
      ls_ap_invoice-header-company_code = is_input_params-from_company.

      ls_ap_invoice-header-document_date = me->get_last_day_of_month(
        iv_year  = is_input_params-selection_year
        iv_month = is_input_params-selection_month
        ).

      ls_ap_invoice-header-posting_date = ls_ap_invoice-header-document_date.

      ls_ap_invoice-header-invoicing_party = |IC{ ls_first_record-bukrs }|.

      ls_ap_invoice-header-document_currency = me->get_document_currency( lv_partner_company ).

      ls_ap_invoice-header-reference_document_no = |{ is_input_params-selection_month }-{ is_input_params-selection_year }-Alloc|.

      ls_ap_invoice-header-accounting_doc_type = 'KR'.
      ls_ap_invoice-header-tax_calculated_auto = abap_true.

      ls_ap_invoice-tax_data-document_currency = ls_ap_invoice-header-document_currency.

      DATA(lv_region) = get_region_for_company( lv_partner_company ).

      ls_ap_invoice-tax_data-tax_code = me->get_ar_tax_code(
*        iv_from_company_code = lv_partner_company
        iv_from_company_code = is_input_params-to_company
        iv_to_company_code   = is_input_params-from_company  ).

      IF NOT ls_ap_invoice-tax_data-tax_code IS INITIAL.
        DATA(lv_tax_amount) = calculate_tax_amount( iv_tax_code    = ls_ap_invoice-tax_data-tax_code
                                                    iv_company     = lv_partner_company
                                                    iv_taxcountry  = lv_region
                                                    iv_base_amount = lv_total_amount ).

        ls_ap_invoice-tax_data = build_tax_item(
          iv_tax_code    = ls_ap_invoice-tax_data-tax_code
          iv_taxcountry  = lv_region
          iv_tax_amount  = lv_tax_amount
          iv_base_amount = lv_total_amount ).

      ENDIF.

      CLEAR lt_prctr_groups.
      LOOP AT lt_current_rassc INTO ls_gl_line.
        INSERT ls_gl_line-prctr INTO TABLE lt_prctr_groups.
      ENDLOOP.

      IF lt_prctr_groups IS INITIAL.
        CONTINUE.
      ENDIF.

      CLEAR lv_total_amount.

      LOOP AT lt_prctr_groups INTO lv_prctr.
        CLEAR lv_prctr_amount.
        CLEAR lv_drcrk.

        LOOP AT lt_current_rassc INTO ls_gl_line WHERE prctr = lv_prctr.
          lv_prctr_amount = lv_prctr_amount + ls_gl_line-amount.
          IF lv_drcrk IS INITIAL.
            lv_drcrk = ls_gl_line-drcrk.
          ENDIF.
        ENDLOOP.

        IF lv_prctr_amount IS INITIAL.
          CONTINUE.
        ENDIF.

*        IF lv_drcrk = 'S'.
*          lv_drcrk = 'H'.
*        ELSE.
*          lv_drcrk = 'S'.
*        ENDIF.

        APPEND VALUE gty_ap_invoice_gl_item(
          debit_credit_code            = lv_drcrk
          document_currency            = ls_ap_invoice-header-document_currency
          gl_account                   = '0025600063'
          supplier_invoice_item_amount = lv_prctr_amount
          profit_center                = lv_prctr
          item_type                    = 'IC_CLEAR'
        ) TO ls_ap_invoice-gl_items.

        lv_total_amount = lv_total_amount + lv_prctr_amount.

        lv_markup_percent = me->get_markup_percentage(
          iv_from_company_code = ls_first_record-bukrs
          iv_to_company_code   = lv_partner_company ).

        lv_markup_amount = lv_prctr_amount * lv_markup_percent / 100.

        IF lv_markup_amount <> 0.
          APPEND VALUE gty_ap_invoice_gl_item(
*            debit_credit_code            = 'S'
            debit_credit_code            = lv_drcrk
            document_currency            = ls_ap_invoice-header-document_currency
            gl_account                   = '0080010004'
            supplier_invoice_item_amount = lv_markup_amount
            profit_center                = lv_prctr
            item_type                    = 'MARKUP'
          ) TO ls_ap_invoice-gl_items.

          lv_total_amount = lv_total_amount + lv_markup_amount.
        ENDIF.
      ENDLOOP.

      lv_wht_code = me->get_wht_code( lv_rassc ).

      IF NOT lv_wht_code IS INITIAL.
        lv_wht_percent = me->get_wht_percentage( lv_wht_code ).

        lv_wht_amount = me->calculate_wht_amount(
          iv_base_amount = lv_total_amount
          iv_wht_percent = lv_wht_percent ).

        IF NOT lv_wht_amount IS INITIAL.
          ls_ap_invoice-wht_data-document_currency    = ls_ap_invoice-header-document_currency.
          ls_ap_invoice-wht_data-withholding_tax_type = 'PH'.
          ls_ap_invoice-wht_data-wht_amount           = lv_wht_amount.
          ls_ap_invoice-wht_data-wht_base_amount      = lv_total_amount.
        ENDIF.
      ENDIF.

      ls_ap_invoice-header-invoice_gross_amount = lv_total_amount - lv_wht_amount.

      APPEND ls_ap_invoice TO rt_ap_invoices.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
