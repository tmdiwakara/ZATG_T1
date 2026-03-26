CLASS lhc_z_r_rtr_customer_receipt DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_rtr_customer_receipt RESULT result.

    METHODS printcstrcptpdf FOR MODIFY
      IMPORTING keys FOR ACTION z_r_rtr_customer_receipt~printcstrcptpdf RESULT result.

ENDCLASS.

CLASS lhc_z_r_rtr_customer_receipt IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD printcstrcptpdf.

    DATA(lt_compcodes) = VALUE zcl_refx_cust_receipt_t2=>gty_bukrs( FOR ls_compcodes IN  VALUE #( keys[ 1 ]-%param-rcompcodes ) ( sign = 'I' option = 'EQ' low = ls_compcodes-companycode ) ).
    DATA(lt_docdates)  = VALUE zcl_refx_cust_receipt_t2=>gty_bldat( FOR ls_docdates  IN  VALUE #( keys[ 1 ]-%param-rdocdates  ) ( sign = 'I' option = 'EQ' low = ls_docdates-docdate ) ).
    DATA(lt_customers) = VALUE zcl_refx_cust_receipt_t2=>gty_kunnr( FOR ls_customers IN  VALUE #( keys[ 1 ]-%param-rcustomers ) ( sign = 'I' option = 'EQ' low = ls_customers-customer ) ).
    DATA(lt_actdocs)   = VALUE zcl_refx_cust_receipt_t2=>gty_belnr( FOR ls_actdocs   IN  VALUE #( keys[ 1 ]-%param-racctdocs  ) ( sign = 'I' option = 'EQ' low = ls_actdocs-accdoc ) ).
    DATA(lt_astcntr)   = VALUE zcl_refx_cust_receipt_t2=>gty_vertn( FOR ls_astcntr   IN  VALUE #( keys[ 1 ]-%param-rastcntrts ) ( sign = 'I' option = 'EQ' low = ls_astcntr-AstCntr ) ).
    DATA(lt_fiscyears) = VALUE zcl_refx_cust_receipt_t2=>gty_gjahr( FOR ls_fiscyears IN  VALUE #( keys[ 1 ]-%param-rfiscyears ) ( sign = 'I' option = 'EQ' low = ls_fiscyears-fiscyear ) ).

    IF ( VALUE abap_boolean( keys[ 1 ]-%param-sendsfrc ) ) EQ abap_true.

      zcl_refx_cust_receipt_t2=>send_slfrc_sync(
        EXPORTING
          it_bukrs   = lt_compcodes
          it_bldat   = lt_docdates
          it_kunnr   = lt_customers
          it_belnr   = lt_actdocs
          it_vertn   = lt_astcntr
          it_gjahr   = lt_fiscyears
        IMPORTING
          ev_message = DATA(lv_msg)
      ).

      result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( sentsfrc = abap_true retmessage = lv_msg ) ) ) .

    ELSE.

      zcl_refx_cust_receipt_t2=>get_cust_recpt_pdf(
        EXPORTING
          it_bukrs      = lt_compcodes
          it_bldat      = lt_docdates
          it_kunnr      = lt_customers
          it_belnr      = lt_actdocs
          it_vertn      = lt_astcntr
          it_gjahr      = lt_fiscyears
        IMPORTING
          ev_pdf_string = DATA(lv_pdf)
      ).
      result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( sentsfrc = abap_false filestream = lv_pdf ) ) ) .

    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_rtr_customer_receipt DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_rtr_customer_receipt IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
