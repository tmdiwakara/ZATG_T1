CLASS zcl_rtr_invoice_validator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_input,
        quarter     TYPE string,
        period      TYPE string,
        invoiceyear TYPE gjahr,
        alloc_type  TYPE string,
      END OF ty_input .
    TYPES:
      BEGIN OF ty_result,
        is_valid     TYPE abap_bool,
        message      TYPE string,
        message_type TYPE string,
      END OF ty_result .

    CONSTANTS gc_gl_account_r1 TYPE hkont VALUE '0020400199' ##NO_TEXT.
    CONSTANTS gc_gl_account_r2 TYPE hkont VALUE '0090000199' ##NO_TEXT.
    CONSTANTS gc_company_code_h TYPE bukrs VALUE '1000' ##NO_TEXT.
    CONSTANTS gc_company_code_r TYPE bukrs VALUE '1100' ##NO_TEXT.
    CONSTANTS gc_gl_account_h TYPE hkont VALUE '0025540002' ##NO_TEXT.
    CONSTANTS gc_gl_bus_tran_type_h TYPE vorgn VALUE 'RFBU' ##NO_TEXT.

    METHODS validate_alloc_type_r
      IMPORTING
        !iv_input        TYPE ty_input
      RETURNING
        VALUE(rs_result) TYPE ty_result .
    METHODS validate_alloc_type_h
      IMPORTING
        !iv_input        TYPE ty_input
      RETURNING
        VALUE(rs_result) TYPE ty_result .
    METHODS calculate_period_range
      IMPORTING
        !iv_quarter    TYPE string
        !iv_period     TYPE string
      EXPORTING
        !ev_poper_low  TYPE poper
        !ev_poper_high TYPE poper .
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_RTR_INVOICE_VALIDATOR IMPLEMENTATION.


  METHOD validate_alloc_type_r.
    DATA: lv_poper_low  TYPE poper,
          lv_poper_high TYPE poper.

    calculate_period_range( EXPORTING iv_quarter = iv_input-quarter
                                     iv_period = iv_input-period
                           IMPORTING ev_poper_low = lv_poper_low
                                    ev_poper_high = lv_poper_high ).

    " Step 1: Read from released CDS view I_GLAccountLineItem
    SELECT accountingdocument,
           fiscalyear,
           companycode,
           glaccount,
           postingkey
      FROM i_glaccountlineitem
      " NOTE: Adjust company code to 1000
      WHERE companycode = @gc_company_code_r
        AND fiscalyear = @iv_input-invoiceyear
        AND fiscalperiod BETWEEN @lv_poper_low AND @lv_poper_high
        AND ( glaccount = @gc_gl_account_r1 OR glaccount = @gc_gl_account_r2 )
        AND ledger = '0L'
        AND sourceledger   = '0L'
        AND businesstransactiontype = 'ACAC'
        INTO TABLE @DATA(lt_gl_items).

    IF sy-subrc = 0.
      " Step 2: Get journal entries to fetch BusinessTransactionType
      SELECT DISTINCT intercompanytransaction AS businesstransactiontype
        FROM i_journalentry
        FOR ALL ENTRIES IN @lt_gl_items
        WHERE accountingdocument = @lt_gl_items-accountingdocument
          AND fiscalyear = @lt_gl_items-fiscalyear
          AND companycode = @lt_gl_items-companycode
          INTO TABLE @DATA(lt_business_transaction_types).

      IF sy-subrc = 0.
        " Step 3: Check if BusinessTransactionType exists in allocation tracking
        SELECT businesstransaction,
               createdat
          FROM z_i_ppm_invoice_alloc_track
          INTO TABLE @DATA(lt_existing_bvorg). "#EC CI_SUBRC

        " Filter results manually
        DATA: lt_filtered_results LIKE lt_existing_bvorg.
        LOOP AT lt_existing_bvorg INTO DATA(ls_existing_check).
          READ TABLE lt_business_transaction_types TRANSPORTING NO FIELDS
            WITH KEY businesstransactiontype = ls_existing_check-businesstransaction.
          IF sy-subrc = 0.
            APPEND ls_existing_check TO lt_filtered_results.
          ENDIF.
        ENDLOOP.

        " Step 4: Validate and return result
        IF lines( lt_filtered_results ) > 0.
          READ TABLE lt_filtered_results INTO DATA(ls_existing) INDEX 1.
          rs_result = VALUE #( is_valid = abap_false
                              message = |Documents are already created on { ls_existing-createdat }|
                              message_type = 'E' ).
        ELSE.
          rs_result = VALUE #( is_valid = abap_true
                              message = 'Data can be posted successfully'
                              message_type = 'S' ).
        ENDIF.
      ELSE.
        rs_result = VALUE #( is_valid = abap_true
                            message = 'No business transaction types found'
                            message_type = 'I' ).
      ENDIF.
    ELSE.
      rs_result = VALUE #( is_valid = abap_true
                          message = 'No records found for validation criteria'
                          message_type = 'I' ).
    ENDIF.
  ENDMETHOD.


  METHOD validate_alloc_type_h.
    DATA: lv_poper_low  TYPE poper,
          lv_poper_high TYPE poper.

    calculate_period_range( EXPORTING iv_quarter = iv_input-quarter
                                     iv_period = iv_input-period
                           IMPORTING ev_poper_low = lv_poper_low
                                    ev_poper_high = lv_poper_high ).

    " Step 1: Read from released CDS view I_GLAccountLineItem
*    SELECT accountingdocument,
*           fiscalyear,
*           companycode,
*           glaccount,
*           postingkey,
*           assignmentreference
*      FROM i_glaccountlineitem
*      " NOTE: Adjust company code to 1000
*      WHERE companycode EQ @gc_company_code_h
*        AND fiscalyear  EQ @iv_input-invoiceyear
*        AND fiscalperiod BETWEEN @lv_poper_low AND @lv_poper_high
*        AND glaccount   EQ @gc_gl_account_h
*        AND ledger      EQ '0L'
*        AND businesstransactiontype EQ @gc_gl_bus_tran_type_h
*        INTO TABLE @DATA(lt_gl_items).

    SELECT a~accountingdocument,
      a~fiscalyear,
      a~companycode,
      a~glaccount,
      a~postingkey,
      a~assignmentreference,
      b~partnercompanycode
 FROM i_glaccountlineitem AS a INNER JOIN z_i_ppm_partner_compcode AS b
      ON a~assignmentreference EQ b~assignment
 " NOTE: Adjust company code to 1000
 WHERE a~companycode EQ @gc_company_code_h
   AND a~fiscalyear  EQ @iv_input-invoiceyear
   AND a~fiscalperiod BETWEEN @lv_poper_low AND @lv_poper_high
   AND a~glaccount   EQ @gc_gl_account_h
   AND a~ledger      EQ '0L'
   AND a~businesstransactiontype EQ @gc_gl_bus_tran_type_h
   INTO TABLE @DATA(lt_gl_items).

    IF sy-subrc = 0.
      " Step 2: Get journal entries to fetch BusinessTransactionType
*      SELECT DISTINCT intercompanytransaction AS businesstransactiontype
*        FROM i_journalentry
*        FOR ALL ENTRIES IN @lt_gl_items
*        WHERE accountingdocument = @lt_gl_items-accountingdocument
*          AND fiscalyear = @lt_gl_items-fiscalyear
*          AND companycode = @lt_gl_items-companycode
*          AND intercompanytransaction IS NOT INITIAL
*          INTO TABLE @DATA(lt_business_transaction_types).



*      IF lines( lt_business_transaction_types ) > 0.
      " Step 3: Check if BusinessTransactionType exists in allocation tracking
*        SELECT businesstransaction,
*               createdat
*          FROM z_i_ppm_invoice_alloc_track
      SELECT sendercompany,
             receivercompany,
             quarter,
             fiscalyear,
             senderdocument,
             businesstransaction,
             createdon
        FROM z_i_ppm_head_alloc_post
        WHERE quarter    EQ @iv_input-quarter
          AND fiscalyear EQ @iv_input-invoiceyear
        INTO TABLE @DATA(lt_existing_bvorg). "#EC CI_SUBRC

      " Filter results manually
      DATA: lt_filtered_results LIKE lt_existing_bvorg.
*        LOOP AT lt_existing_bvorg INTO DATA(ls_existing_check).
*          READ TABLE lt_business_transaction_types TRANSPORTING NO FIELDS
*            WITH KEY table_line = ls_existing_check-businesstransaction.
**            WITH KEY table_line = ls_existing_check-businesstransaction.
*          IF sy-subrc = 0.
*            APPEND ls_existing_check TO lt_filtered_results.
*          ENDIF.
*        ENDLOOP.

      LOOP AT lt_existing_bvorg INTO DATA(ls_existing_check).
        READ TABLE lt_gl_items TRANSPORTING NO FIELDS
          WITH KEY partnercompanycode = ls_existing_check-receivercompany.
*            WITH KEY table_line = ls_existing_check-businesstransaction.
        IF sy-subrc = 0.
          APPEND ls_existing_check TO lt_filtered_results.
        ENDIF.
      ENDLOOP.


      " Step 4: Validate and return result
      IF lines( lt_filtered_results ) > 0.
        READ TABLE lt_filtered_results INTO DATA(ls_existing) INDEX 1.
        rs_result = VALUE #( is_valid = abap_false
*                              message = |Documents are already created on { ls_existing-createdat }|
                            message = |Documents are already created on { ls_existing-createdon }|
                            message_type = 'E' ).
      ELSE.
        rs_result = VALUE #( is_valid = abap_true
                            message = 'Data can be posted successfully'
                            message_type = 'S' ).
      ENDIF.
*    ELSE.
*      rs_result = VALUE #( is_valid = abap_true
*                          message = 'No business transaction types found'
*                          message_type = 'I' ).
*      ENDIF.
    ELSE.
      rs_result = VALUE #( is_valid = abap_true
                          message = 'No records found for validation criteria'
                          message_type = 'I' ).
    ENDIF.

  ENDMETHOD.


  METHOD calculate_period_range.
    CASE iv_quarter.
      WHEN '1'.
        ev_poper_low = '001'.
        ev_poper_high = '003'.
      WHEN '2'.
        ev_poper_low = '004'.
        ev_poper_high = '006'.
      WHEN '3'.
        ev_poper_low = '007'.
        ev_poper_high = '009'.
      WHEN '4'.
        ev_poper_low = '010'.
        ev_poper_high = '012'.
      WHEN OTHERS.
        " If specific period is provided, use it
        ev_poper_low = |{ iv_period ALPHA = IN }|.
        ev_poper_high = |{ iv_period ALPHA = IN }|.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
