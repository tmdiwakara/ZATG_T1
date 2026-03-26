CLASS zcl_rtr_ar_invoice_posting DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      " Structure types
      BEGIN OF gty_header,
        original_ref_doc_type     TYPE string,
        business_transaction_type TYPE string,
        accounting_doc_type       TYPE blart,
        doc_header_text           TYPE bktxt,
        created_by_user           TYPE syuname,
        company_code              TYPE bukrs,
        document_date             TYPE bldat,
        posting_date              TYPE budat,
        assignment                TYPE dzuonr,
        awref                     TYPE awref,
      END OF gty_header .
    TYPES:
      BEGIN OF gty_debtor_item,
        reference_doc_item   TYPE buzei,
        debtor_customer      TYPE kunnr,
        amount_in_trans_curr TYPE wrbtr,
        currency_code        TYPE waers,
        tax_code             TYPE mwskz,
      END OF gty_debtor_item .
    TYPES:
      BEGIN OF gty_tax_item,
        tax_code             TYPE mwskz,
        amount_in_trans_curr TYPE wrbtr,
        tax_base_amount      TYPE wrbtr,
        tax_amount           TYPE wrbtr,
        taxcountry           TYPE land1,
        condition_type       TYPE kschl,
      END OF gty_tax_item .
    TYPES:
      BEGIN OF gty_tax_item_ap,
        document_currency TYPE waers,
        tax_code          TYPE mwskz,
        tax_amount        TYPE wrbtr,
      END OF gty_tax_item_ap .
    TYPES:
      BEGIN OF gty_gl_item,
        gl_account           TYPE hkont,
        amount_in_trans_curr TYPE wrbtr,
        dr_cr_indicator      TYPE shkzg,
        profit_center        TYPE prctr,
        tax_code             TYPE mwskz,
      END OF gty_gl_item .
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
      BEGIN OF gty_prctr_aggregate,
        profit_center TYPE prctr,
        drcrk         TYPE shkzg,
        amount        TYPE wrbtr,
      END OF gty_prctr_aggregate .
    TYPES:
      gtt_prctr_aggregate TYPE HASHED TABLE OF gty_prctr_aggregate WITH UNIQUE KEY profit_center .
    TYPES:
                " Define table type for gl_items first with explicit key
      gtt_gl_items_for_invoice TYPE STANDARD TABLE OF gty_gl_item WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      BEGIN OF gty_ar_invoice,
        header      TYPE gty_header,
        debtor_item TYPE gty_debtor_item,
        tax_item    TYPE gty_tax_item,
        gl_items    TYPE gtt_gl_items_for_invoice,
        awref       TYPE awref,
        bvorg       TYPE fac_bvorg,                         "FUT 1202
      END OF gty_ar_invoice .
    TYPES:
                " Table types for each structure
      gtt_header        TYPE STANDARD TABLE OF gty_header WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_debtor_items  TYPE STANDARD TABLE OF gty_debtor_item WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_tax_items     TYPE STANDARD TABLE OF gty_tax_item WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_gl_items      TYPE STANDARD TABLE OF gty_gl_item WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_ar_invoices   TYPE STANDARD TABLE OF gty_ar_invoice WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_acdoca        TYPE STANDARD TABLE OF gty_acdoca WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_gl_accounts   TYPE STANDARD TABLE OF hkont WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      gtt_company_codes TYPE STANDARD TABLE OF bukrs WITH NON-UNIQUE DEFAULT KEY .
    TYPES:
      BEGIN OF gty_partner_key,
        bukrs TYPE bukrs,
        rassc TYPE rassc,
      END OF gty_partner_key .
    TYPES:
      gtt_partner_keys TYPE SORTED TABLE OF gty_partner_key WITH UNIQUE KEY bukrs rassc .

    " Constants for hard-coded values
    CONSTANTS gc_doc_type TYPE string VALUE 'BKPFF' ##NO_TEXT.
    CONSTANTS gc_business_trans TYPE string VALUE 'RFBU' ##NO_TEXT.
    CONSTANTS gc_accounting_doc TYPE blart VALUE 'DR' ##NO_TEXT.
    CONSTANTS gc_witht_type TYPE string VALUE 'PH' ##NO_TEXT.
    CONSTANTS gc_company_prefix TYPE string VALUE 'IC' ##NO_TEXT.
    CONSTANTS gc_from_company TYPE bukrs VALUE '1100' ##NO_TEXT.
    CONSTANTS gc_wht_gl_account TYPE hkont VALUE '0080000003' ##NO_TEXT.
    CONSTANTS gc_markup_gl_account TYPE hkont VALUE '0080010002' ##NO_TEXT.
    CONSTANTS gc_gl_account_r1 TYPE hkont VALUE '0090000198' ##NO_TEXT.
    CONSTANTS gc_gl_account_r2 TYPE hkont VALUE '0090000199' ##NO_TEXT.
    CONSTANTS gc_gl_account_header TYPE hkont VALUE '0025540002' ##NO_TEXT.

    METHODS process_ar_invoices
      IMPORTING
        !iv_year            TYPE gjahr
        !iv_quarter         TYPE zchar3 OPTIONAL
        !it_gl_accounts     TYPE gtt_gl_accounts
        !it_company_codes   TYPE gtt_company_codes
        !iv_period_end_date TYPE bldat
      RETURNING
        VALUE(rt_invoices)  TYPE gtt_ar_invoices .
    METHODS process_ar_invoices_retail
      IMPORTING
        !iv_year            TYPE gjahr
        !it_gl_accounts     TYPE gtt_gl_accounts
        !it_company_codes   TYPE gtt_company_codes
        !iv_period_end_date TYPE bldat
        !iv_period          TYPE zchar3 OPTIONAL
      RETURNING
        VALUE(rt_invoices)  TYPE gtt_ar_invoices .
    METHODS get_retail_company
      IMPORTING
        !iv_setid         TYPE setnamenew
      RETURNING
        VALUE(RT_COMPANY) TYPE gtt_company_codes .
  PROTECTED SECTION.
private section.

  methods CHECK_CIT_GROUPING
    importing
      !IV_BUKRS type BUKRS
      !IV_RASSC type BUKRS
    returning
      value(RV_SAME_GROUP) type ABAP_BOOL .
  methods GET_MARKUP_PERCENTAGE
    importing
      !IV_FROM_REGION type LAND1
      !IV_TO_REGION type LAND1
      !IV_DATE type BLDAT
    returning
      value(RV_MARKUP_PCT) type DECFLOAT16 .
  methods GET_AR_TAX_CODE
    importing
      !IV_FROM_BUKRS type BUKRS
      !IV_TO_BUKRS type BUKRS
    returning
      value(RV_TAX_CODE) type MWSKZ .
  methods GET_WHT_TAX_CODE
    importing
      !IV_RASSC type BUKRS
      !IT_ACDOCA_DATA type gtt_ACDOCA optional
    exporting
      !EV_WHT_TYPE type STRING
    returning
      value(RV_WHT_CODE) type STRING .
  methods GET_WHT_PERCENTAGE
    importing
      !IV_WHT_CODE type STRING
      !IV_WHT_TYPE type STRING optional
    returning
      value(RV_WHT_PCT) type DECFLOAT16 .
  methods GET_REGION_FOR_COMPANY
    importing
      !IV_BUKRS type BUKRS
    returning
      value(RV_LAND1) type LAND1 .
  methods GET_CURRENCY_FOR_COMPANY
    importing
      !IV_BUKRS type BUKRS
    returning
      value(RV_WAERS) type WAERS .
  methods BUILD_HEADER
    importing
      !IV_BUKRS type BUKRS
      !IV_RASSC type BUKRS
      !IV_PERIOD_END_DATE type BLDAT
      !IV_ASSIGNMENT type DZUONR optional
    returning
      value(RS_HEADER) type gty_HEADER .
  methods BUILD_DEBTOR_ITEM
    importing
      !IV_RASSC type RASSC
      !IV_BUKRS type BUKRS
      !IV_TOTAL_AMOUNT type WRBTR
      !IV_TAX_CODE type MWSKZ
    returning
      value(RS_DEBTOR) type gty_DEBTOR_ITEM .
  methods BUILD_TAX_ITEM
    importing
      !IV_TAX_CODE type MWSKZ
      !IV_BASE_AMOUNT type WRBTR
      !IV_TAXCOUNTRY type LAND1
      !IV_TAX_AMOUNT type WRBTR
    returning
      value(RS_TAX) type gty_TAX_ITEM .
  methods BUILD_GL_ITEMS_WITH_WHT_MARKUP
    importing
      !IT_ACDOCA_FILTERED type gtt_ACDOCA
      !IV_GL_ACCOUNT type HKONT
      !IV_WHT_PCT type QSATZ
      !IV_MARKUP_PCT type DECFLOAT16
      !IV_WHT_GL_ACCOUNT type HKONT
      !IV_MARKUP_GL_ACCOUNT type HKONT
      !IV_TAXCODE type MWSKZ
    returning
      value(RT_GL_ITEMS) type gtt_GL_ITEMS .
  methods BUILD_GL_ITEMS_WITH_WHT_ONLY
    importing
      !IT_ACDOCA_FILTERED type gtt_ACDOCA
      !IV_GL_ACCOUNT type HKONT
      !IV_WHT_PCT type QSATZ
      !IV_WHT_GL_ACCOUNT type HKONT
      !IV_TAXCODE type MWSKZ
    returning
      value(RT_GL_ITEMS) type gtt_GL_ITEMS .
  methods CONVERT_PARTNER_COMPANY
    importing
      !IV_RASSC type RASSC
    returning
      value(RV_BUKRS) type BUKRS .
  methods BUILD_GL_ITEMS_FOR_90000198
    importing
      !IT_ACDOCA_FILTERED type gtt_ACDOCA
      !IV_WHT_PCT type QSATZ
      !IV_MARKUP_PCT type DECFLOAT16
      !IV_WHT_GL_ACCOUNT type HKONT
      !IV_MARKUP_GL_ACCOUNT type HKONT
      !IV_TAXCODE type MWSKZ
    returning
      value(RT_GL_ITEMS) type gtt_GL_ITEMS .
  methods BUILD_GL_ITEMS_FOR_90000199
    importing
      !IT_ACDOCA_FILTERED type gtt_ACDOCA
      !IV_WHT_PCT type QSATZ
      !IV_WHT_GL_ACCOUNT type HKONT
      !IV_TAXCODE type MWSKZ
    returning
      value(RT_GL_ITEMS) type gtt_GL_ITEMS .
  methods CALCULATE_TOTAL_AMOUNT
    importing
      !IT_ACDOCA type gtt_ACDOCA
      !IV_WHT_PCT type QSATZ
    returning
      value(RV_TOTAL) type WRBTR .
  methods GET_PARTNER_COMP_CODE
    importing
      !IV_ZUONR type DZUONR
    returning
      value(RV_PARTNER_CC) type BUKRS .
  methods BUILD_GL_ITEMS_FOR_HEAD_OFFICE
    importing
      !IT_ACDOCA_FILTERED type gtt_ACDOCA
      !IV_WHT_PCT type QSATZ
      !IV_MARKUP_PCT type DECFLOAT16
      !IV_WHT_GL_ACCOUNT type HKONT
      !IV_MARKUP_GL_ACCOUNT type HKONT
      !IV_TAXCODE type MWSKZ
    returning
      value(RT_GL_ITEMS) type gtt_GL_ITEMS .
  methods CALCULATE_TAX_AMOUNT
    importing
      !IV_TAX_CODE type MWSKZ
      !IV_BASE_AMOUNT type WRBTR
      !IV_TAXCOUNTRY type LAND1
    returning
      value(RV_TAX_AMOUNT) type WRBTR .
  methods CALCULATE_MARKUP_AMOUNT
    importing
      !IT_ACDOCA type gtt_ACDOCA
      !IV_MARKUP_PCT type DECFLOAT16
    returning
      value(RV_TOTAL) type DECFLOAT16 .
ENDCLASS.



CLASS ZCL_RTR_AR_INVOICE_POSTING IMPLEMENTATION.


  METHOD process_ar_invoices.

    DATA: lt_acdoca_data          TYPE gtt_acdoca,
          lt_gl_account_lines     TYPE gtt_acdoca,
          lt_partner_lines        TYPE gtt_acdoca,
          lt_gl_items_for_account TYPE gtt_gl_items,
          ls_invoice              TYPE gty_ar_invoice,
          lv_markup_pct           TYPE decfloat16,
          lv_markup_date          TYPE bldat,
          lv_wht_pct              TYPE qsatz,
          lv_ar_tax_code          TYPE mwskz,
          lv_from_region          TYPE land1,
          lv_to_region            TYPE land1,
          lv_wht_code             TYPE string,
          lv_total_amount         TYPE wrbtr,
          lt_company_codes        TYPE gtt_company_codes,
          lt_company_code_range   TYPE RANGE OF bukrs,
          lt_distinct_gl_accounts TYPE gtt_gl_accounts,
          lt_partner_groups       TYPE gtt_partner_keys,
          ls_partner              TYPE gty_partner_key,
          ls_first_line           TYPE gty_acdoca,
          lv_rassc4               TYPE bukrs,
          lv_rassc6               TYPE rassc,
          lv_cit_diff             TYPE zchar1.

    lt_company_codes = it_company_codes.

    IF lt_company_codes IS INITIAL OR it_gl_accounts IS INITIAL.
      RETURN.
    ENDIF.

    SORT lt_company_codes.
    DELETE ADJACENT DUPLICATES FROM lt_company_codes.

    lt_company_code_range = VALUE #( FOR lv_bukrs IN lt_company_codes ( sign = 'I'
                                                                        option = 'EQ'
                                                                        low = lv_bukrs ) ).

    IF lt_company_code_range IS INITIAL.
      RETURN.
    ENDIF.

    lt_distinct_gl_accounts = it_gl_accounts.

    SORT lt_distinct_gl_accounts.
    DELETE ADJACENT DUPLICATES FROM lt_distinct_gl_accounts.

    IF lt_distinct_gl_accounts IS INITIAL.
      RETURN.
    ENDIF.

    IF NOT iv_quarter IS INITIAL.
      DATA(lo_validator) = NEW zcl_rtr_invoice_validator( ).
      lo_validator->calculate_period_range( EXPORTING iv_quarter = CONV #( iv_quarter )
                                                      iv_period  = space
                                            IMPORTING ev_poper_low  = DATA(lv_poper_low)
                                                      ev_poper_high = DATA(lv_poper_high) ).
    ENDIF.


    " Fetch journal entry records from I_GLAccountLineItem based on year and GL accounts
    SELECT companycode                 AS bukrs,
           partnercompany              AS rassc,
           glaccount                   AS racct,
           profitcenter                AS prctr,
           amountintransactioncurrency AS hsl,
           debitcreditcode             AS drcrk,
           postingdate                 AS netdt,
           assignmentreference         AS zuonr,
           accountingdocument          AS belnr,
           referencedocument           AS awref
      FROM i_glaccountlineitem WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @lt_distinct_gl_accounts
      WHERE fiscalyear = @iv_year
        AND glaccount = @lt_distinct_gl_accounts-table_line
        AND fiscalperiod BETWEEN @lv_poper_low AND @lv_poper_high
        AND assignmentreference IS NOT INITIAL
        AND companycode IN @lt_company_code_range
        AND ledger = '0L'
        AND sourceledger   = '0L'
        AND businesstransactiontype = 'RFBU'
        AND reversalreferencedocument IS INITIAL
      INTO CORRESPONDING FIELDS OF TABLE @lt_acdoca_data. "#EC CI_FAE_LINES_ENSURED

    IF sy-subrc NE 0.
      RETURN.
    ELSE.
      CLEAR: lt_partner_groups.
      SELECT DISTINCT assignment AS zuonr,
                      partnercompanycode AS rassc
        FROM z_i_ppm_partner_compcode
        FOR ALL ENTRIES IN @lt_acdoca_data
        WHERE assignment EQ @lt_acdoca_data-zuonr
        INTO TABLE @DATA(lt_partner_company). "#EC CI_FAE_LINES_ENSURED
      IF sy-subrc NE 0.
        CLEAR lt_partner_company.
      ENDIF.
    ENDIF.

    LOOP AT lt_distinct_gl_accounts INTO DATA(lv_gl_account).

      CLEAR: lt_gl_account_lines, lt_partner_groups.

      LOOP AT lt_acdoca_data ASSIGNING FIELD-SYMBOL(<lf_s_acdoca_all>)
           WHERE racct = lv_gl_account.

        IF <lf_s_acdoca_all>-rassc IS INITIAL.
          <lf_s_acdoca_all>-rassc = VALUE #( lt_partner_company[ zuonr = <lf_s_acdoca_all>-zuonr ]-rassc  ).
        ENDIF.

        APPEND <lf_s_acdoca_all> TO lt_gl_account_lines.

        INSERT VALUE gty_partner_key(
          bukrs = <lf_s_acdoca_all>-bukrs
          rassc = <lf_s_acdoca_all>-rassc ) INTO TABLE lt_partner_groups.

      ENDLOOP.

      IF lt_gl_account_lines IS INITIAL OR lt_partner_groups IS INITIAL.
        CONTINUE.
      ENDIF.

      LOOP AT lt_partner_groups INTO ls_partner.
        CLEAR: ls_invoice, lt_partner_lines, lt_gl_items_for_account,
        lv_cit_diff,lv_markup_pct."FUT:1221

        LOOP AT lt_gl_account_lines INTO DATA(ls_account_line)
             WHERE bukrs = ls_partner-bukrs
               AND rassc = ls_partner-rassc.
          APPEND ls_account_line TO lt_partner_lines.
        ENDLOOP.

        IF lt_partner_lines IS INITIAL.
          CONTINUE.
        ENDIF.

        lv_rassc4 = |{ ls_partner-rassc ALPHA = OUT }|.

        lv_rassc6 = ls_partner-rassc.
        lv_rassc4 = convert_partner_company( lv_rassc6 ).

        IF lv_rassc4 IS INITIAL.
          CONTINUE.
        ENDIF.

        IF check_cit_grouping( iv_bukrs = ls_partner-bukrs iv_rassc = lv_rassc4 ) = abap_false.
*          CONTINUE.
*          DATA(lv_cit_diff) = abap_true. ***FUT -1221
           lv_cit_diff = abap_true."***FUT -1221
        ENDIF.

        READ TABLE lt_partner_lines INTO ls_first_line INDEX 1.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        lv_from_region = get_region_for_company( ls_partner-bukrs ).
        lv_to_region   = get_region_for_company( lv_rassc4 ).

        IF ls_first_line-netdt IS NOT INITIAL.
          lv_markup_date = ls_first_line-netdt.
        ELSE.
          lv_markup_date = iv_period_end_date.
        ENDIF.

        IF lv_cit_diff EQ abap_true.
          lv_markup_pct = get_markup_percentage(
            iv_from_region = lv_from_region
            iv_to_region   = lv_to_region
            iv_date        = lv_markup_date ).
        ELSE.
          CLEAR lv_markup_pct.
        ENDIF.

        IF NOT lv_markup_pct IS INITIAL.
          DATA(lv_total_amount_markup) = calculate_markup_amount(
            it_acdoca = lt_partner_lines
            iv_markup_pct = lv_markup_pct ).
        ELSE.
          CLEAR lv_total_amount_markup.
        ENDIF.

        lv_ar_tax_code = get_ar_tax_code(
          iv_from_bukrs = ls_partner-bukrs
          iv_to_bukrs   = lv_rassc4 ).

        lv_wht_code = get_wht_tax_code( lv_rassc4 ).
        lv_wht_pct = get_wht_percentage( lv_wht_code ).

        lv_total_amount = calculate_total_amount(
          it_acdoca = lt_partner_lines
          iv_wht_pct = lv_wht_pct ).

        ls_invoice-header = build_header(
          iv_bukrs = ls_partner-bukrs
          iv_rassc = lv_rassc4
          iv_period_end_date = iv_period_end_date
          iv_assignment = ls_first_line-zuonr ).

        DATA(lv_tax_amount) = calculate_tax_amount( iv_tax_code = lv_ar_tax_code
                                                    iv_taxcountry = lv_to_region
                                                    iv_base_amount = lv_total_amount ).

        ls_invoice-tax_item = build_tax_item(
          iv_tax_code    = lv_ar_tax_code
          iv_taxcountry  = lv_to_region
          iv_tax_amount  = lv_tax_amount
          iv_base_amount = lv_total_amount ).

*        lv_total_amount = lv_total_amount + lv_total_amount_markup + lv_tax_amount.
        lv_total_amount = lv_total_amount + lv_total_amount_markup.

        ls_invoice-debtor_item = build_debtor_item(
          iv_rassc = lv_rassc6
          iv_bukrs = ls_partner-bukrs
          iv_tax_code = lv_ar_tax_code
          iv_total_amount = lv_total_amount ).


        CLEAR ls_invoice-gl_items.

        CASE lv_gl_account.
          WHEN gc_gl_account_r1.
            lt_gl_items_for_account = build_gl_items_for_90000198(
              it_acdoca_filtered   = lt_partner_lines
              iv_wht_pct           = lv_wht_pct
              iv_markup_pct        = lv_markup_pct
              iv_wht_gl_account    = gc_wht_gl_account
              iv_markup_gl_account = gc_markup_gl_account
              iv_taxcode           = lv_ar_tax_code
            ).
          WHEN gc_gl_account_r2.
            lt_gl_items_for_account = build_gl_items_for_90000199(
              it_acdoca_filtered = lt_partner_lines
              iv_wht_pct         = lv_wht_pct
              iv_wht_gl_account  = gc_wht_gl_account
              iv_taxcode           = lv_ar_tax_code
            ).
          WHEN gc_gl_account_header.
            lt_gl_items_for_account = build_gl_items_for_head_office(
              it_acdoca_filtered   = lt_partner_lines
              iv_wht_pct           = lv_wht_pct
              iv_markup_pct        = lv_markup_pct
              iv_wht_gl_account    = gc_wht_gl_account
              iv_markup_gl_account = gc_markup_gl_account
              iv_taxcode           = lv_ar_tax_code
            ).
          WHEN OTHERS.
            lt_gl_items_for_account = build_gl_items_with_wht_only(
              it_acdoca_filtered = lt_partner_lines
              iv_gl_account      = lv_gl_account
              iv_wht_pct         = lv_wht_pct
              iv_wht_gl_account  = gc_wht_gl_account
              iv_taxcode         = lv_ar_tax_code
            ).
        ENDCASE.

        IF lt_gl_items_for_account IS INITIAL.
          CONTINUE.
        ENDIF.

        ls_invoice-gl_items = lt_gl_items_for_account.

        APPEND ls_invoice TO rt_invoices.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.


  METHOD check_cit_grouping.

    DATA: lv_cit_group1 TYPE string,
          lv_cit_group2 TYPE string.

    SELECT SINGLE citgroup
      FROM z_i_ppm_company_cit_mapping
      WHERE companycode = @iv_bukrs
      INTO @lv_cit_group1.

    IF sy-subrc = 0.
      SELECT SINGLE citgroup
        FROM z_i_ppm_company_cit_mapping
        WHERE companycode = @iv_rassc
        INTO @lv_cit_group2.

      IF sy-subrc = 0 AND lv_cit_group1 = lv_cit_group2.
        rv_same_group = abap_true.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD get_markup_percentage.
    DATA: lv_markup_temp TYPE p LENGTH 16 DECIMALS 2.

    SELECT SINGLE markuppercentage
      FROM z_i_ppm_regional_markup_rates
      WHERE fromregion = @iv_from_region
        AND toregion = @iv_to_region
        AND validfromdate <= @iv_date
        AND validtodate >= @iv_date
      INTO @lv_markup_temp.

    IF sy-subrc = 0.
      rv_markup_pct = lv_markup_temp.
    ELSE.
      rv_markup_pct = 0.
    ENDIF.
  ENDMETHOD.


  METHOD get_ar_tax_code.
    SELECT SINGLE outputtaxcode
      FROM z_i_ppm_cross_company_tax_cfg
      WHERE fromcompanycode = @gc_from_company
        AND tocompanycode = @iv_to_bukrs
      INTO @rv_tax_code.

    IF sy-subrc <> 0.
      CLEAR rv_tax_code.
    ENDIF.
  ENDMETHOD.


  METHOD get_wht_tax_code.
    DATA: lv_vendor_id TYPE lifnr,
          lv_country   TYPE land1.

    IF iv_rassc IS INITIAL.
      CLEAR rv_wht_code.
      RETURN.
    ENDIF.

    lv_vendor_id = |{ gc_company_prefix }{ iv_rassc }|.

    SELECT SINGLE country
      FROM i_supplier WITH PRIVILEGED ACCESS
      WHERE supplier = @lv_vendor_id
      INTO @lv_country.

    IF sy-subrc = 0 AND lv_country IS NOT INITIAL.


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
          AND reversalreferencedocument IS INITIAL
        INTO TABLE @DATA(lt_acdoca_data). "#EC CI_FAE_LINES_ENSURED
      IF sy-subrc EQ 0.
        SELECT withholdingtaxtype, withholdingtaxcode
          FROM z_i_ppm_country_wht_config
          FOR ALL ENTRIES IN @it_acdoca_data
          WHERE country EQ @lv_country
            AND account EQ @it_acdoca_data-racct
          INTO TABLE @DATA(lt_wht_code).
        IF sy-subrc EQ 0.
          rv_wht_code = VALUE #( lt_wht_code[ 1 ]-withholdingtaxcode OPTIONAL ).
          ev_wht_type = VALUE #( lt_wht_code[ 1 ]-withholdingtaxtype OPTIONAL ).
        ENDIF.
      ENDIF.
    ENDIF.

*    IF rv_wht_code IS INITIAL.
*      rv_wht_code = 'PH01'.
*    ENDIF.

  ENDMETHOD.


  METHOD get_wht_percentage.
    " TODO: Replace with appropriate CDS view or custom logic
    " T059Z table access is not permitted in this environment
    " You may need to create a custom CDS view for WHT percentage lookup

    " Default WHT percentage - customize based on your requirements
    " rv_wht_pct = '5.00'.  " 5% default WHT

    " Alternative: Use custom table or CDS view
    " SELECT SINGLE WhTaxPercentage
    "   FROM YourCustomWHTView
    "   WHERE WithholdingTaxType = @gc_witht_type
    "     AND WithholdingTaxCode = @iv_wht_code
    "   INTO @rv_wht_pct.
    CLEAR rv_wht_pct.
    SELECT SINGLE withholdingtaxpercent
      FROM i_extendedwhldgtaxcode
*      WHERE withholdingtaxtype = @gc_witht_type
      WHERE withholdingtaxtype = @iv_wht_type
        AND withholdingtaxcode = @iv_wht_code
      INTO @DATA(lv_wht_pct).
    IF sy-subrc EQ 0.
      rv_wht_pct = CONV #( lv_wht_pct ).
    ENDIF.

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


  METHOD get_currency_for_company.
    SELECT SINGLE currency
      FROM i_companycode
      WHERE companycode = @iv_bukrs
      INTO @rv_waers.

    IF sy-subrc <> 0.
      CLEAR rv_waers.
    ENDIF.
  ENDMETHOD.


  METHOD build_header.
    rs_header-original_ref_doc_type = gc_doc_type.
    rs_header-business_transaction_type = gc_business_trans.
    rs_header-accounting_doc_type = gc_accounting_doc.
    rs_header-doc_header_text = |Allocation-AR Inv-CC-{ iv_rassc }|.
    rs_header-created_by_user = sy-uname.
    rs_header-company_code = iv_bukrs.
    rs_header-document_date = iv_period_end_date.
    rs_header-posting_date = iv_period_end_date.
    rs_header-assignment = iv_assignment.
  ENDMETHOD.


  METHOD build_debtor_item.

    DATA(lv_partner_company) = convert_partner_company( iv_rassc ).

    IF lv_partner_company IS INITIAL.
      lv_partner_company = iv_rassc.
    ENDIF.

    SHIFT lv_partner_company LEFT DELETING LEADING '0'.

    IF lv_partner_company IS INITIAL.
      lv_partner_company = '0'.
    ENDIF.

    lv_partner_company = |{ lv_partner_company WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.

    rs_debtor-debtor_customer = |{ gc_company_prefix }{ lv_partner_company }|.
    rs_debtor-reference_doc_item = '01'.
    rs_debtor-amount_in_trans_curr = iv_total_amount.
    rs_debtor-currency_code = get_currency_for_company( iv_bukrs ).
    rs_debtor-tax_code = iv_tax_code.

  ENDMETHOD.


  METHOD build_tax_item.
    rs_tax-tax_code = iv_tax_code.
*    rs_tax-amount_in_trans_curr = iv_base_amount + iv_tax_amount.
    rs_tax-tax_base_amount = iv_base_amount.
    rs_tax-tax_amount = iv_tax_amount.
    rs_tax-taxcountry = iv_taxcountry.
  ENDMETHOD.


  METHOD build_gl_items_with_wht_markup.
    DATA: ls_gl_item     TYPE gty_gl_item,
          lt_prctr_agg   TYPE gtt_prctr_aggregate,
          ls_prctr_agg   TYPE gty_prctr_aggregate,
          lv_amount      TYPE wrbtr,
          lv_base_amount TYPE wrbtr,
          lv_wht_amount  TYPE wrbtr,
          lv_markup_amt  TYPE wrbtr,
          lv_drcr        TYPE shkzg.

    LOOP AT it_acdoca_filtered INTO DATA(ls_acdoca).
      lv_amount = ls_acdoca-hsl * -1.
      READ TABLE lt_prctr_agg INTO ls_prctr_agg WITH TABLE KEY profit_center = ls_acdoca-prctr.
      IF sy-subrc = 0.
        ls_prctr_agg-amount = ls_prctr_agg-amount + lv_amount.
        IF ls_prctr_agg-drcrk IS INITIAL.
          ls_prctr_agg-drcrk = ls_acdoca-drcrk.
        ENDIF.
        MODIFY TABLE lt_prctr_agg FROM ls_prctr_agg.
      ELSE.
        INSERT VALUE gty_prctr_aggregate(
          profit_center = ls_acdoca-prctr
          drcrk         = ls_acdoca-drcrk
          amount        = lv_amount ) INTO TABLE lt_prctr_agg.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_prctr_agg INTO ls_prctr_agg.
      IF ls_prctr_agg-amount IS INITIAL.
        CONTINUE.
      ENDIF.

      lv_base_amount = ls_prctr_agg-amount.
      lv_drcr = COND #( WHEN ls_prctr_agg-drcrk = 'S' THEN 'H' ELSE 'S' ).

      CLEAR ls_gl_item.
      ls_gl_item-gl_account = iv_gl_account.
      ls_gl_item-amount_in_trans_curr = lv_base_amount.
      ls_gl_item-dr_cr_indicator = lv_drcr.
      ls_gl_item-profit_center = ls_prctr_agg-profit_center.
      ls_gl_item-tax_code = iv_taxcode.
      APPEND ls_gl_item TO rt_gl_items.

      IF iv_wht_gl_account IS NOT INITIAL.
        lv_wht_amount = lv_base_amount * iv_wht_pct / 100.
*        lv_wht_amount = abs( lv_wht_amount )."FUT 1221
        IF lv_wht_amount <> 0.
          CLEAR ls_gl_item.
          ls_gl_item-gl_account = iv_wht_gl_account.
          ls_gl_item-amount_in_trans_curr = lv_wht_amount.
          ls_gl_item-dr_cr_indicator = 'S'."FUT 1221
*          ls_gl_item-dr_cr_indicator = 'H'."FUT 1221
          ls_gl_item-profit_center = ls_prctr_agg-profit_center.
          ls_gl_item-tax_code = iv_taxcode.
          APPEND ls_gl_item TO rt_gl_items.
        ENDIF.
      ENDIF.

      IF iv_markup_gl_account IS NOT INITIAL.
        lv_markup_amt = lv_base_amount * iv_markup_pct / 100.
        IF lv_markup_amt <> 0.
          CLEAR ls_gl_item.
          ls_gl_item-gl_account = iv_markup_gl_account.
          ls_gl_item-amount_in_trans_curr = abs( lv_markup_amt ).  " Use absolute value
          ls_gl_item-dr_cr_indicator = 'S'.
          ls_gl_item-profit_center = ls_prctr_agg-profit_center.
          ls_gl_item-tax_code = iv_taxcode.
          APPEND ls_gl_item TO rt_gl_items.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD build_gl_items_with_wht_only.
    DATA: ls_gl_item     TYPE gty_gl_item,
          lt_prctr_agg   TYPE gtt_prctr_aggregate,
          ls_prctr_agg   TYPE gty_prctr_aggregate,
          lv_amount      TYPE wrbtr,
          lv_base_amount TYPE wrbtr,
          lv_wht_amount  TYPE wrbtr,
          lv_drcr        TYPE shkzg.

    LOOP AT it_acdoca_filtered INTO DATA(ls_acdoca).
      lv_amount = ls_acdoca-hsl * -1.
      READ TABLE lt_prctr_agg INTO ls_prctr_agg WITH TABLE KEY profit_center = ls_acdoca-prctr.
      IF sy-subrc = 0.
        ls_prctr_agg-amount = ls_prctr_agg-amount + lv_amount.
        IF ls_prctr_agg-drcrk IS INITIAL.
          ls_prctr_agg-drcrk = ls_acdoca-drcrk.
        ENDIF.
        MODIFY TABLE lt_prctr_agg FROM ls_prctr_agg.
      ELSE.
        INSERT VALUE gty_prctr_aggregate(
          profit_center = ls_acdoca-prctr
          drcrk         = ls_acdoca-drcrk
          amount        = lv_amount ) INTO TABLE lt_prctr_agg.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_prctr_agg INTO ls_prctr_agg.
      IF ls_prctr_agg-amount IS INITIAL.
        CONTINUE.
      ENDIF.

      lv_base_amount = ls_prctr_agg-amount.
      lv_drcr = COND #( WHEN ls_prctr_agg-drcrk = 'S' THEN 'H' ELSE 'S' ).

      CLEAR ls_gl_item.
      ls_gl_item-gl_account = iv_gl_account.
      ls_gl_item-amount_in_trans_curr = abs( lv_base_amount ).  " Use absolute value for RAP API
      ls_gl_item-dr_cr_indicator = lv_drcr.
      ls_gl_item-profit_center = ls_prctr_agg-profit_center.
      APPEND ls_gl_item TO rt_gl_items.

      IF iv_wht_gl_account IS NOT INITIAL.
        lv_wht_amount = lv_base_amount * iv_wht_pct / 100.
*        lv_wht_amount = abs( lv_wht_amount ).               "FUT 1221
        IF lv_wht_amount <> 0.
          CLEAR ls_gl_item.
          ls_gl_item-gl_account = iv_wht_gl_account.
          ls_gl_item-amount_in_trans_curr = abs( lv_wht_amount ).  " Use absolute value
          ls_gl_item-dr_cr_indicator = 'S'."FUT 1221
*          ls_gl_item-dr_cr_indicator = 'H'."FUT 1221
          ls_gl_item-profit_center = ls_prctr_agg-profit_center.
          APPEND ls_gl_item TO rt_gl_items.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD calculate_total_amount.

    DATA: lv_sum         TYPE wrbtr,
          lv_wht_expense TYPE wrbtr.

    LOOP AT it_acdoca INTO DATA(ls_acdoca).
      lv_sum = lv_sum + ( ls_acdoca-hsl * -1 ).
    ENDLOOP.

    lv_wht_expense = lv_sum * iv_wht_pct / 100.
    rv_total = lv_sum - lv_wht_expense.

    " For AR posting via RAP API, customer amount must be positive (debit)
    " SAP determines debit/credit automatically, so we need absolute value
    rv_total = abs( rv_total ).

  ENDMETHOD.


  METHOD build_gl_items_for_90000198.
    rt_gl_items = build_gl_items_with_wht_markup(
      it_acdoca_filtered   = it_acdoca_filtered
      iv_gl_account        = gc_gl_account_r1
      iv_wht_pct           = iv_wht_pct
      iv_markup_pct        = iv_markup_pct
      iv_wht_gl_account    = iv_wht_gl_account
      iv_taxcode           = iv_taxcode
      iv_markup_gl_account = iv_markup_gl_account ).
  ENDMETHOD.


  METHOD build_gl_items_for_90000199.

    rt_gl_items = build_gl_items_with_wht_only(
      it_acdoca_filtered = it_acdoca_filtered
      iv_gl_account      = gc_gl_account_r2
      iv_wht_pct         = iv_wht_pct
      iv_wht_gl_account  = iv_wht_gl_account
      iv_taxcode         = iv_taxcode ).

  ENDMETHOD.


  METHOD convert_partner_company.
    rv_bukrs = ''.

    IF iv_rassc IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_rassc_str) = CONV string( iv_rassc ).
    SHIFT lv_rassc_str LEFT DELETING LEADING space.

    DATA(lv_length) = strlen( lv_rassc_str ).

    IF lv_length <= 4.
      rv_bukrs = |{ lv_rassc_str WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.
      RETURN.
    ENDIF.

    DATA(lv_offset) = lv_length - 4.
    rv_bukrs = lv_rassc_str+lv_offset(4).
  ENDMETHOD.


  METHOD get_partner_comp_code.

    SELECT SINGLE partnercompanycode
      FROM z_i_ppm_partner_compcode
      WHERE assignment EQ @iv_zuonr
      INTO @rv_partner_cc.
    IF sy-subrc <> 0.
      CLEAR rv_partner_cc.
    ENDIF.

  ENDMETHOD.


  METHOD build_gl_items_for_head_office.

    rt_gl_items = build_gl_items_with_wht_markup(
      it_acdoca_filtered   = it_acdoca_filtered
      iv_gl_account        = gc_gl_account_header
      iv_wht_pct           = iv_wht_pct
      iv_markup_pct        = iv_markup_pct
      iv_wht_gl_account    = iv_wht_gl_account
      iv_taxcode           = iv_taxcode
      iv_markup_gl_account = iv_markup_gl_account ).

  ENDMETHOD.


METHOD calculate_tax_amount.

  CLEAR rv_tax_amount.
  SELECT SINGLE kbetr
    FROM z_i_tax_classification
    WHERE kappl EQ 'TX'
      AND kschl EQ 'MWAS'
      AND aland EQ @iv_taxcountry
      AND mwskz EQ @iv_tax_code
    INTO @DATA(lv_tax).
  IF sy-subrc EQ 0.
    rv_tax_amount = iv_base_amount * ( lv_tax / 10 ).
    rv_tax_amount = rv_tax_amount / 100.
  ENDIF.

ENDMETHOD.


  METHOD calculate_markup_amount.

    DATA: lv_sum         TYPE wrbtr,
          lv_wht_expense TYPE wrbtr.

    LOOP AT it_acdoca INTO DATA(ls_acdoca).
      lv_sum = lv_sum + ( ls_acdoca-hsl * -1 ).
    ENDLOOP.

*    lv_wht_expense = lv_sum * iv_wht_pct / 100.
*    rv_total = lv_sum - lv_wht_expense.
*
    rv_total = lv_sum * iv_markup_pct / 100 .

    " For AR posting via RAP API, customer amount must be positive (debit)
    " SAP determines debit/credit automatically, so we need absolute value
    rv_total = abs( rv_total ).

  ENDMETHOD.


  METHOD get_retail_company.

    DATA: ls_company LIKE LINE OF RT_COMPANY.

    SELECT DISTINCT
      setrangesign,
      setrangeoption,
      setrangefromvalue
      FROM z_i_rtr_setleaf
      WHERE setid EQ @iv_setid
      INTO TABLE @DATA(lt_comp).
    IF sy-subrc EQ 0.
      CLEAR ls_company.
      LOOP AT lt_comp INTO DATA(ls_comp).
        ls_company = ls_comp-setrangefromvalue.
        APPEND ls_company TO RT_COMPANY.
        CLEAR ls_company.
      ENDLOOP.

*      RT_COMPANY = VALUE #( FOR ls_comp IN lt_comp ( table_line = ls_comp-setrangefromvalue ) ).
    ENDIF.

  ENDMETHOD.


  METHOD process_ar_invoices_retail.

    DATA: lt_acdoca_data           TYPE gtt_acdoca,
          lt_gl_account_lines      TYPE gtt_acdoca,
          lt_partner_lines         TYPE gtt_acdoca,
          lt_gl_items_for_account  TYPE gtt_gl_items,
          lt_gl_items_for_90000198 TYPE gtt_gl_items,
          lt_gl_items_for_90000199 TYPE gtt_gl_items,
          ls_invoice               TYPE gty_ar_invoice,
          lv_markup_pct            TYPE decfloat16,
          lv_markup_date           TYPE bldat,
          lv_wht_pct               TYPE qsatz,
          lv_ar_tax_code           TYPE mwskz,
          lv_from_region           TYPE land1,
          lv_to_region             TYPE land1,
          lv_wht_code              TYPE string,
          lv_total_amount          TYPE wrbtr,
          lt_company_codes         TYPE gtt_company_codes,
          lt_company_code_range    TYPE RANGE OF bukrs,
          lt_distinct_gl_accounts  TYPE gtt_gl_accounts,
          lt_partner_groups        TYPE gtt_partner_keys,
          ls_partner               TYPE gty_partner_key,
          ls_first_line            TYPE gty_acdoca,
          lv_rassc4                TYPE bukrs,
          lv_period                TYPE monat,
          lv_rassc6                TYPE rassc,
          lv_cit_diff              TYPE zchar1.

    lt_company_codes = it_company_codes.

    IF lt_company_codes IS INITIAL OR it_gl_accounts IS INITIAL.
      RETURN.
    ENDIF.

    SORT lt_company_codes.
    DELETE ADJACENT DUPLICATES FROM lt_company_codes.

    lt_company_code_range = VALUE #( FOR lv_bukrs IN lt_company_codes ( sign = 'I'
                                                                        option = 'EQ'
                                                                        low = lv_bukrs ) ).

    IF lt_company_code_range IS INITIAL.
      RETURN.
    ENDIF.

    lv_period = CONV #( iv_period ).

    lt_distinct_gl_accounts = it_gl_accounts.

    SORT lt_distinct_gl_accounts.
    DELETE ADJACENT DUPLICATES FROM lt_distinct_gl_accounts.

    IF lt_distinct_gl_accounts IS INITIAL.
      RETURN.
    ENDIF.

    " Fetch journal entry records from I_GLAccountLineItem based on year and GL accounts
    SELECT companycode                 AS bukrs,
           partnercompany              AS rassc,
           glaccount                   AS racct,
           profitcenter                AS prctr,
           amountintransactioncurrency AS hsl,
           debitcreditcode             AS drcrk,
           postingdate                 AS netdt,
           assignmentreference         AS zuonr,
           accountingdocument          AS belnr,
           referencedocument           AS awref
      FROM i_glaccountlineitem WITH PRIVILEGED ACCESS
      FOR ALL ENTRIES IN @lt_distinct_gl_accounts
      WHERE fiscalyear EQ @iv_year
        AND glaccount EQ @lt_distinct_gl_accounts-table_line
*        AND assignmentreference IS NOT INITIAL
        AND fiscalperiod EQ @lv_period
        AND companycode IN @lt_company_code_range
        AND ledger EQ '0L'
        AND sourceledger EQ '0L'
        AND businesstransactioncategory = 'ACAC'
        AND reversalreferencedocument IS INITIAL
      INTO CORRESPONDING FIELDS OF TABLE @lt_acdoca_data. "#EC CI_FAE_LINES_ENSURED

    IF  sy-subrc NE 0.
      RETURN.
    ELSE.

      LOOP AT lt_acdoca_data ASSIGNING FIELD-SYMBOL(<lf_s_acdoca>).
        <lf_s_acdoca>-awref_msg = CONV #( <lf_s_acdoca>-awref ).
        SHIFT <lf_s_acdoca>-awref_msg LEFT DELETING LEADING '0'.
      ENDLOOP.

      SELECT * FROM z_i_rtr_alloc_run
        FOR ALL ENTRIES IN @lt_acdoca_data
        WHERE systemmessagevariable4 EQ @lt_acdoca_data-awref_msg
          AND systemmessagenumber = '100'
          AND systemmessagevariable2 IN @lt_company_code_range
          AND allocationcycle IS NOT INITIAL
        INTO TABLE @DATA(lt_run).
      IF sy-subrc EQ 0.

        LOOP AT lt_run ASSIGNING FIELD-SYMBOL(<lf_s_run>).
          <lf_s_run>-allocationcycle = <lf_s_run>-allocationcycle+2(8).
        ENDLOOP.

        SELECT companycode,
               cycle
          FROM z_i_ppm_alloc_origin
          FOR ALL ENTRIES IN @lt_run
          WHERE companycode IN @lt_company_code_range
            AND cycle EQ @lt_run-allocationcycle
          INTO TABLE @DATA(lt_origin).
        IF sy-subrc EQ 0.
          SORT lt_origin BY companycode.
        ENDIF.
      ENDIF.

      LOOP AT lt_acdoca_data ASSIGNING <lf_s_acdoca>.
        DATA(ls_run) = VALUE #( lt_run[ systemmessagevariable2 = <lf_s_acdoca>-bukrs
                                        systemmessagevariable4 = <lf_s_acdoca>-awref_msg ] OPTIONAL ).
        IF NOT ls_run IS INITIAL.
          DATA(ls_origin) = VALUE #( lt_origin[ companycode = <lf_s_acdoca>-bukrs
                                                cycle = ls_run-allocationcycle ] OPTIONAL ).
          IF ls_origin IS INITIAL.
            <lf_s_acdoca>-bukrs = abap_true.
          ENDIF.
        ELSE.
          <lf_s_acdoca>-bukrs = abap_true.
        ENDIF.
        CLEAR ls_origin.
      ENDLOOP.

      DELETE lt_acdoca_data WHERE bukrs EQ abap_true.
**FUT 1202
      SELECT companycode,fiscalyear,accountingdocument,intercompanytransaction FROM i_journalentry
        FOR ALL ENTRIES IN @lt_acdoca_data
        WHERE companycode EQ @lt_acdoca_data-bukrs
        AND   fiscalyear EQ @iv_year
        AND   accountingdocument EQ @lt_acdoca_data-belnr
        INTO TABLE @DATA(lt_bvorg).
      IF sy-subrc NE 0.
        CLEAR lt_bvorg.
      ENDIF.
**FUT 1202
*      CLEAR: lt_partner_groups.
*      SELECT DISTINCT assignment AS zuonr,
*                      partnercompanycode AS rassc
*        FROM z_i_ppm_partner_compcode
*        FOR ALL ENTRIES IN @lt_acdoca_data
*        WHERE assignment EQ @lt_acdoca_data-zuonr
*        INTO TABLE @DATA(lt_partner_company).
*      IF sy-subrc NE 0.
*        CLEAR lt_partner_company.
*      ENDIF.
    ENDIF.

    SORT lt_acdoca_data BY bukrs rassc racct prctr.

    CLEAR: lt_gl_account_lines, lt_partner_groups.

    LOOP AT lt_acdoca_data ASSIGNING FIELD-SYMBOL(<lf_s_acdoca_all>).

      APPEND <lf_s_acdoca_all> TO lt_gl_account_lines.

      INSERT VALUE gty_partner_key(
        bukrs = <lf_s_acdoca_all>-bukrs
        rassc = <lf_s_acdoca_all>-rassc ) INTO TABLE lt_partner_groups.
    ENDLOOP.

    LOOP AT lt_partner_groups INTO ls_partner.
      CLEAR: ls_invoice, lt_partner_lines, lt_gl_items_for_account,lv_cit_diff.

      LOOP AT lt_gl_account_lines INTO DATA(ls_account_line)
           WHERE bukrs = ls_partner-bukrs
             AND rassc = ls_partner-rassc.
        APPEND ls_account_line TO lt_partner_lines.
      ENDLOOP.

      IF lt_partner_lines IS INITIAL.
        CONTINUE.
      ENDIF.

      DATA(lt_temp_gl) = lt_partner_lines.
      DATA(lt_gl) = lt_partner_lines.

      LOOP AT lt_partner_lines INTO DATA(ls_partner_lines).

        CLEAR:ls_invoice-gl_items,lv_cit_diff.

*        CASE lv_gl_account.
        CASE ls_partner_lines-racct.
          WHEN gc_gl_account_r1.

            CLEAR lt_temp_gl.
            lt_temp_gl = lt_gl.
            DELETE lt_temp_gl WHERE racct NE ls_partner_lines-racct.
            DELETE lt_temp_gl WHERE prctr NE ls_partner_lines-prctr.

            lv_rassc4 = |{ ls_partner_lines-rassc ALPHA = OUT }|.

            lv_rassc6 = ls_partner_lines-rassc.
            lv_rassc4 = convert_partner_company( lv_rassc6 ).

            IF lv_rassc4 IS INITIAL.
              CONTINUE.
            ENDIF.

            IF check_cit_grouping( iv_bukrs = ls_partner_lines-bukrs iv_rassc = lv_rassc4 ) = abap_false.
*          CONTINUE.
*              DATA(lv_cit_diff) = abap_true.
              lv_cit_diff = abap_true.
            ENDIF.

*            READ TABLE lt_partner_lines INTO ls_first_line INDEX 1.
            READ TABLE lt_temp_gl INTO ls_first_line INDEX 1.
            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            lv_from_region = get_region_for_company( ls_partner_lines-bukrs ).
            lv_to_region   = get_region_for_company( lv_rassc4 ).

            IF ls_first_line-netdt IS NOT INITIAL.
              lv_markup_date = ls_first_line-netdt.
            ELSE.
              lv_markup_date = iv_period_end_date.
            ENDIF.

            IF lv_cit_diff EQ abap_true.
              lv_markup_pct = get_markup_percentage(
                iv_from_region = lv_from_region
                iv_to_region   = lv_to_region
                iv_date        = lv_markup_date ).
            ELSE.
              CLEAR lv_markup_pct.
            ENDIF.

            IF NOT lv_markup_pct IS INITIAL.
              DATA(lv_total_amount_markup) = calculate_markup_amount(
*                it_acdoca = lt_partner_lines
                it_acdoca = lt_temp_gl
                iv_markup_pct = lv_markup_pct ).
            ELSE.
              CLEAR lv_total_amount_markup.
            ENDIF.

            lv_ar_tax_code = get_ar_tax_code(
              iv_from_bukrs = ls_partner_lines-bukrs
              iv_to_bukrs   = lv_rassc4 ).

            DATA: lv_wht_type TYPE string.

            lv_wht_code = get_wht_tax_code( EXPORTING iv_rassc = lv_rassc4
*                                                  lt_acdoca_data = lt_acdoca_data
*                                                      lt_acdoca_data = lt_partner_lines
                                                      it_acdoca_data = lt_temp_gl
                                            IMPORTING ev_wht_type = lv_wht_type ).

            lv_wht_pct = get_wht_percentage( iv_wht_code = lv_wht_code
                                             iv_wht_type = lv_wht_type ).

            lv_total_amount = calculate_total_amount(
*              it_acdoca = lt_partner_lines
              it_acdoca = lt_temp_gl
              iv_wht_pct = lv_wht_pct ).

            ls_invoice-header = build_header(
              iv_bukrs = ls_partner_lines-bukrs
              iv_rassc = lv_rassc4
              iv_period_end_date = iv_period_end_date
              iv_assignment = ls_partner_lines-zuonr ).

            DATA(lv_tax_amount) = calculate_tax_amount( iv_tax_code = lv_ar_tax_code
                                                        iv_taxcountry = lv_to_region
                                                        iv_base_amount = lv_total_amount ).

            ls_invoice-tax_item = build_tax_item(
              iv_tax_code    = lv_ar_tax_code
*          iv_taxcountry  = lv_to_region
              iv_taxcountry  = lv_from_region
              iv_tax_amount  = lv_tax_amount
              iv_base_amount = lv_total_amount ).

*        lv_total_amount = lv_total_amount + lv_total_amount_markup + lv_tax_amount.
            lv_total_amount = lv_total_amount + lv_total_amount_markup.

            ls_invoice-debtor_item = build_debtor_item(
              iv_rassc = lv_rassc6
              iv_bukrs = ls_partner_lines-bukrs
              iv_tax_code = lv_ar_tax_code
              iv_total_amount = lv_total_amount ).

            ls_invoice-awref = ls_first_line-awref.

            lt_gl_items_for_90000198 = build_gl_items_for_90000198(
*              it_acdoca_filtered   = lt_partner_lines
              it_acdoca_filtered   = lt_temp_gl
              iv_wht_pct           = lv_wht_pct
              iv_markup_pct        = lv_markup_pct
              iv_wht_gl_account    = gc_wht_gl_account
              iv_markup_gl_account = gc_markup_gl_account
              iv_taxcode           = lv_ar_tax_code
            ).
            APPEND LINES OF lt_gl_items_for_90000198 TO lt_gl_items_for_account .

          WHEN gc_gl_account_r2.

            CLEAR lt_temp_gl.
            lt_temp_gl = lt_gl.
            DELETE lt_temp_gl WHERE racct NE ls_partner_lines-racct.

            lv_rassc4 = |{ ls_partner_lines-rassc ALPHA = OUT }|.

            lv_rassc6 = ls_partner_lines-rassc.
            lv_rassc4 = convert_partner_company( lv_rassc6 ).

            IF lv_rassc4 IS INITIAL.
              CONTINUE.
            ENDIF.

            IF check_cit_grouping( iv_bukrs = ls_partner_lines-bukrs iv_rassc = lv_rassc4 ) = abap_false.
*          CONTINUE.
              lv_cit_diff = abap_true.
            ENDIF.

*            READ TABLE lt_partner_lines INTO ls_first_line INDEX 1.
            READ TABLE lt_temp_gl INTO ls_first_line INDEX 1.
            IF sy-subrc <> 0.
              CONTINUE.
            ENDIF.

            lv_from_region = get_region_for_company( ls_partner_lines-bukrs ).
            lv_to_region   = get_region_for_company( lv_rassc4 ).

            IF ls_first_line-netdt IS NOT INITIAL.
              lv_markup_date = ls_first_line-netdt.
            ELSE.
              lv_markup_date = iv_period_end_date.
            ENDIF.

            IF lv_cit_diff EQ abap_true.
              lv_markup_pct = get_markup_percentage(
                iv_from_region = lv_from_region
                iv_to_region   = lv_to_region
                iv_date        = lv_markup_date ).
            ELSE.
              CLEAR lv_markup_pct.
            ENDIF.

            IF NOT lv_markup_pct IS INITIAL.
              lv_total_amount_markup = calculate_markup_amount(
*                it_acdoca = lt_partner_lines
                it_acdoca = lt_temp_gl
                iv_markup_pct = lv_markup_pct ).
            ELSE.
              CLEAR lv_total_amount_markup.
            ENDIF.

            lv_ar_tax_code = get_ar_tax_code(
              iv_from_bukrs = ls_partner_lines-bukrs
              iv_to_bukrs   = lv_rassc4 ).

*            DATA: lv_wht_type TYPE string.

            lv_wht_code = get_wht_tax_code( EXPORTING iv_rassc = lv_rassc4
*                                                  lt_acdoca_data = lt_acdoca_data
*                                                      lt_acdoca_data = lt_partner_lines
                                                      it_acdoca_data = lt_temp_gl
                                            IMPORTING ev_wht_type = lv_wht_type ).

            lv_wht_pct = get_wht_percentage( iv_wht_code = lv_wht_code
                                             iv_wht_type = lv_wht_type ).

            lv_total_amount = calculate_total_amount(
*              it_acdoca = lt_partner_lines
              it_acdoca = lt_temp_gl
              iv_wht_pct = lv_wht_pct ).

            ls_invoice-header = build_header(
              iv_bukrs = ls_partner_lines-bukrs
              iv_rassc = lv_rassc4
              iv_period_end_date = iv_period_end_date
              iv_assignment = ls_partner_lines-zuonr ).

            lv_tax_amount = calculate_tax_amount( iv_tax_code = lv_ar_tax_code
                                                  iv_taxcountry = lv_to_region
                                                  iv_base_amount = lv_total_amount ).

            ls_invoice-tax_item = build_tax_item(
              iv_tax_code    = lv_ar_tax_code
*          iv_taxcountry  = lv_to_region
              iv_taxcountry  = lv_from_region
              iv_tax_amount  = lv_tax_amount
              iv_base_amount = lv_total_amount ).

*        lv_total_amount = lv_total_amount + lv_total_amount_markup + lv_tax_amount.
            lv_total_amount = lv_total_amount + lv_total_amount_markup.

            ls_invoice-debtor_item = build_debtor_item(
              iv_rassc = lv_rassc6
              iv_bukrs = ls_partner_lines-bukrs
              iv_tax_code = lv_ar_tax_code
              iv_total_amount = lv_total_amount ).

            ls_invoice-awref = ls_first_line-awref.

            lt_gl_items_for_90000199 = build_gl_items_for_90000199(
*              it_acdoca_filtered = lt_partner_lines
              it_acdoca_filtered = lt_temp_gl
              iv_wht_pct         = lv_wht_pct
              iv_wht_gl_account  = gc_wht_gl_account
              iv_taxcode         = lv_ar_tax_code
            ).
            APPEND LINES OF lt_gl_items_for_90000199 TO lt_gl_items_for_account .

          WHEN OTHERS.

            lt_gl_items_for_account = build_gl_items_with_wht_only(
              it_acdoca_filtered = lt_partner_lines
*              iv_gl_account      = lv_gl_account
              iv_gl_account      = ls_partner_lines-racct
              iv_wht_pct         = lv_wht_pct
              iv_wht_gl_account  = gc_wht_gl_account
              iv_taxcode         = lv_ar_tax_code
            ).
        ENDCASE.

        IF lt_gl_items_for_account IS INITIAL.
          CONTINUE.
        ENDIF.

***FUT 1202
        READ TABLE lt_bvorg INTO DATA(ls_bvorg) WITH KEY companycode = ls_partner_lines-bukrs
                                                         accountingdocument = ls_partner_lines-belnr.
        IF sy-subrc EQ 0.
          ls_invoice-bvorg = ls_bvorg-intercompanytransaction.
        ENDIF.
***FUT 1202

      ENDLOOP.

      ls_invoice-gl_items = lt_gl_items_for_account.

      APPEND ls_invoice TO rt_invoices.
    ENDLOOP.
*    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
