CLASS lhc_invoiceprint DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR invoiceprint RESULT result.
    METHODS get_print_form FOR READ
      IMPORTING keys FOR FUNCTION invoiceprint~get_print_form RESULT result.

ENDCLASS.

CLASS lhc_invoiceprint IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD get_print_form.
    DATA: lv_bank_dtls      TYPE zbank_cd,
          lv_binary         TYPE xstring,
          lv_invoice_number TYPE vbeln_vf.


    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Consider Only One record
    DATA(lv_key) = keys[ 1 ].

    READ ENTITIES OF z_r_otc_taxinvoiceprint IN LOCAL MODE
    ENTITY invoiceprint
    FIELDS ( formtype ) WITH VALUE #( ( billingdocument = lv_key-%param-billingdocument ) )
    RESULT DATA(lt_billdoc).

    DATA(lv_billdoc) = lt_billdoc[ 1 ].

    lv_invoice_number = lv_key-%param-billingdocument.
    lv_bank_dtls = lv_key-%param-bankaccountnumber.

    IF lv_billdoc-formtype = 'TAX'.
      DATA(lo_obj) = NEW zcl_otc_taxinvoice( ). "_intctiv_poc(  ).

      lo_obj->interactive_form_printing(
        EXPORTING
          invoice_number = lv_invoice_number
          bank_dtls      = lv_bank_dtls
        IMPORTING
          form_binary    = lv_binary
      ).
    ELSEIF lv_billdoc-formtype = 'CRDE'.
      DATA(cd_note) = NEW zcl_otc_billing_doc(  ).

      cd_note->interactive_form_printing(
        EXPORTING
          invoice_number = lv_invoice_number
          bank_dtls      = lv_bank_dtls
        IMPORTING
          form_binary    = lv_binary
      ).
    ENDIF.

    result = VALUE #( ( %cid                      = lv_key-%cid
                        %param-bankaccountnumber = lv_key-%param-bankaccountnumber
                        %param-billingdocument = lv_key-%param-billingdocument
                        %param-filestream = lv_binary ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_taxinvoiceprint DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_taxinvoiceprint IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
