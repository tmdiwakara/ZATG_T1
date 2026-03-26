CLASS lhc_z_r_refx_cust_tenants DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_refx_cust_tenants RESULT result.

ENDCLASS.

CLASS lhc_z_r_refx_cust_tenants IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_refx_cust_tenants DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_refx_cust_tenants IMPLEMENTATION.

  METHOD save_modified.
    TYPES: BEGIN OF ty_key_journal,
             accountingdocument   TYPE z_r_refx_cust_tenants-accountingdocument,
             companycode          TYPE z_r_refx_cust_tenants-companycode,
             ledger               TYPE z_r_refx_cust_tenants-ledger,
             financialaccounttype TYPE z_r_refx_cust_tenants-financialaccounttype,
             longtext_lines       TYPE zif_wrap_save_text=>tt_tline,
           END OF ty_key_journal.

    TYPES: BEGIN OF ty_key_customer,
             customer       TYPE i_customer-customer,
             companycode    TYPE z_r_refx_cust_tenants-companycode,
             longtext_lines TYPE zif_wrap_save_text=>tt_tline,
           END OF ty_key_customer.

    TYPES: tt_key_journal  TYPE STANDARD TABLE OF ty_key_journal WITH EMPTY KEY,
           tt_key_customer TYPE STANDARD TABLE OF ty_key_customer WITH EMPTY KEY.

    DATA: lt_key_journal  TYPE tt_key_journal,
          lt_key_customer TYPE tt_key_customer,
          lt_tlines       TYPE  zif_wrap_save_text=>tt_tline,
          ls_head         TYPE  zif_wrap_save_text=>ls_head.

    LOOP AT create-z_r_refx_cust_tenants INTO DATA(ls_create).

      " Step 1: Split longtext into 132-char chunks
      CLEAR lt_tlines.
      DATA(lv_text) = ls_create-longtext.

      DATA(lv_offset) = 0.

      DO strlen( lv_text ) DIV 132 + 1 TIMES.
        DATA(lv_chunk) = lv_text+lv_offset(132).
        APPEND VALUE #( tdline = lv_chunk ) TO lt_tlines.
        lv_offset = lv_offset + 132.
      ENDDO.

      IF ls_create-accountingdocument IS NOT INITIAL.
        " Step 2: Append to lt_keys1
        APPEND VALUE ty_key_journal(
          accountingdocument     = ls_create-accountingdocument
          companycode            = ls_create-companycode
          ledger                 = ls_create-ledger
          financialaccounttype   = ls_create-financialaccounttype
          longtext_lines         = lt_tlines
        ) TO lt_key_journal.
      ENDIF.

      CLEAR lt_tlines.
      DATA(lv_text_cust) = ls_create-longtext.
      DATA(lv_offset1) = 0.

      DO strlen( lv_text_cust ) DIV 132 + 1 TIMES.
        DATA(lv_chunk2) = lv_text_cust+lv_offset1(132).
        APPEND VALUE #( tdline = lv_chunk2 ) TO lt_tlines.
        lv_offset = lv_offset + 132.
      ENDDO.

      IF ls_create-customer IS NOT INITIAL.
        " Step 2: Append to lt_keys1
        APPEND VALUE ty_key_customer(
          customer               = ls_create-customer
          companycode            = ls_create-customer_comapnycode
          longtext_lines         = lt_tlines
        ) TO lt_key_customer.
      ENDIF.

    ENDLOOP.

    " 4. Query CDS view I_JournalEntryItem using FOR ALL ENTRIES
    IF lt_key_journal IS NOT INITIAL.
      SELECT * FROM i_journalentryitem
        FOR ALL ENTRIES IN @lt_key_journal
        WHERE accountingdocument = @lt_key_journal-accountingdocument
          AND companycode  = @lt_key_journal-companycode
          AND ledger       = @lt_key_journal-ledger
          AND financialaccounttype = @lt_key_journal-financialaccounttype
          AND sourceledger = '0L'
          INTO TABLE @DATA(lt_items).

      IF sy-subrc EQ 0.
        " No COMMIT WORK — RAP or framework will commit if needed
        IF lt_items IS NOT INITIAL.
          LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<lfs_item>).

            CLEAR :lt_tlines.
            TRY.
                DATA(ls_key) = lt_key_journal[
                  accountingdocument   = <lfs_item>-accountingdocument
                  companycode          = <lfs_item>-companycode
                  ledger               = <lfs_item>-ledger
                  financialaccounttype = <lfs_item>-financialaccounttype
                ].
              CATCH cx_sy_itab_line_not_found INTO DATA(lx_not_found).
            ENDTRY.

            IF ls_key-longtext_lines IS NOT INITIAL.
              DATA(lv_lineitem) = <lfs_item>-ledgergllineitem+3(3).  " Skips first 2 characters
              CLEAR:ls_head.
              ls_head-tdobject = 'DOC_ITEM'.
              ls_head-tdname   = |{ ls_key-companycode }{ ls_key-accountingdocument }{ <lfs_item>-fiscalyear }{  lv_lineitem }|.
              ls_head-tdid  = '0001'.
              ls_head-tdspras = sy-langu.

              zcl_wrap_factory_save_text=>save_text_instance( )->save_text(
                EXPORTING
                  is_header            = ls_head
                  iv_savemode_direct   = 'X'
                CHANGING
                  ct_lines             = ls_key-longtext_lines
              ).
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.
    ENDIF.
    IF lt_key_customer IS NOT INITIAL.
      LOOP AT lt_key_customer ASSIGNING FIELD-SYMBOL(<lfs_customer>).

        IF <lfs_customer>-longtext_lines IS ASSIGNED.
          CLEAR:ls_head.
          ls_head-tdobject = 'KNB1'.
          ls_head-tdname   = |{ <lfs_customer>-customer }{ <lfs_customer>-companycode }|.
          ls_head-tdid  = '0001'.
          ls_head-tdspras = sy-langu.

          zcl_wrap_factory_save_text=>save_text_instance( )->save_text(
            EXPORTING
              is_header            = ls_head
              iv_savemode_direct   = 'X'
            CHANGING
              ct_lines             = <lfs_customer>-longtext_lines
          ).
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
