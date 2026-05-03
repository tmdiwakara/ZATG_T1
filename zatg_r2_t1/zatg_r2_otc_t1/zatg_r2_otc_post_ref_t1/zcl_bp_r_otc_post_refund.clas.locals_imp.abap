CLASS lhc_postrefund DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR postrefund RESULT result.
    METHODS calculatepostrefund FOR MODIFY
      IMPORTING keys FOR ACTION postrefund~calculatepostrefund RESULT result.

ENDCLASS.

CLASS lhc_postrefund IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD calculatepostrefund.

    TYPES : BEGIN OF lty_field_value,
              field TYPE zchar128,
              value TYPE zchar200,
            END OF lty_field_value.


    DATA : ls_postrefund            TYPE z_a_otc_post_refund,
           lt_payment               TYPE STANDARD TABLE OF z_a_otc_post_refund_payment,
           ls_postrefundout         TYPE z_a_otc_post_refund_out,
           ls_postrefundout_gl      TYPE z_a_otc_post_refund_gl,
           lt_postrefundout_gl      TYPE STANDARD TABLE OF z_a_otc_post_refund_gl,
           ls_postrefundout_mapping TYPE z_a_otc_post_refund_mapping,
           lt_postrefundout_mapping TYPE STANDARD TABLE OF z_a_otc_post_refund_mapping,
           lv_total_tax             TYPE mwsbp,
           lv_total_net             TYPE netpr,
           ls_result                LIKE LINE OF result,
           ls_gl                    LIKE LINE OF ls_result-%param-gl,
           lt_gl                    LIKE ls_result-%param-gl,
           ls_mapping               LIKE LINE OF ls_gl-mapping,
           lt_mapping               LIKE ls_gl-mapping,
           ls_fieldvalue            TYPE lty_field_value,
           lt_fieldvalue            TYPE STANDARD TABLE OF lty_field_value,
           lv_offset                TYPE i VALUE 0,
           lv_remaining             TYPE i,
           lv_length                TYPE i VALUE 12,
           lv_substringpref         TYPE string, " Added by TM6653
           lv_substringsuf          TYPE string, " Added by TM6653
           lv_value                 TYPE string, " Added by TM6653
           lv_company_code_cancel   TYPE vkorg,
           lv_so                    TYPE vbeln,
           lt_otc_mapping           TYPE STANDARD TABLE OF       z_i_otc_mapping.

    CONSTANTS :lc_action_gl_magento TYPE string VALUE 'GLACCOUNT_MAGENTO',
               lc_action_gl_sfcc    TYPE string VALUE 'GLACCOUNT_SFCC',
               lc_action_pc         TYPE string VALUE 'PROFITCENTER',
               lc_ricef_id_i0038    TYPE string VALUE 'OTC-IB-I0038',
               lc_magento           TYPE string VALUE 'Magento',
               lc_sfcc              TYPE string VALUE 'SFCC'.

    FIELD-SYMBOLS: <lf_pay1>  TYPE any,
                   <lf_pay2>  TYPE any,
                   <lf_pay3>  TYPE any,
                   <lf_value> TYPE any. " Added by TM6653


    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).
      ls_postrefund-customerorderid = <lf_key>-%param-customerorderid.
      ls_postrefund-rmanumber = <lf_key>-%param-rmanumber.
      ls_postrefund-sourcesystem = <lf_key>-%param-sourcesystem.
      ls_postrefund-cancellationid = <lf_key>-%param-cancellationid.
    ENDLOOP.

    lt_payment = CORRESPONDING #( keys[ 1 ]-%param-payment ).

    IF ls_postrefund-cancellationid IS  INITIAL. "return scenario

      SELECT SINGLE FROM z_i_salesdoc
        FIELDS salesdocument ,salesorganization
           WHERE customerreference = @ls_postrefund-rmanumber
              INTO @DATA(ls_salesdoc).

      IF sy-subrc NE 0.
        ls_postrefundout-isinvalid = 'Y'.
      ELSE.
        ls_postrefundout-isinvalid = 'N'.

        SELECT SINGLE FROM i_journalentry
          FIELDS documentreferenceid
               WHERE documentreferenceid = @ls_salesdoc-salesdocument AND companycode = @ls_salesdoc-salesorganization  AND reversedocument IS INITIAL
                  INTO @DATA(lv_docrefid).
        IF sy-subrc = 0.
*          ls_postrefundout-isduplicate = 'Y'. " commented on 04-Dec-2025 by TM5687 for testing purpose
          ls_postrefundout-isduplicate = 'N'. " Added on 04-Dec-2025 by TM5687 for testing purpose
        ELSE.
          ls_postrefundout-isduplicate = 'N'.


        ENDIF.
      ENDIF.

    ELSE."sfcc cancallation scenario

      SELECT SINGLE FROM z_i_salesdoc
     FIELDS  salesorganization
        WHERE salesdocument = @ls_postrefund-customerorderid
           INTO @lv_company_code_cancel.

      IF sy-subrc NE 0.
        CLEAR  lv_company_code_cancel.
      ENDIF.

      SELECT SINGLE salesorder
      FROM  z_i_otc_order_payment
      WHERE cancellationid = @ls_postrefund-cancellationid
      INTO @lv_so.

      IF sy-subrc NE 0.
        CLEAR  lv_so.
      ENDIF.

      ls_postrefundout-isduplicate = 'N'.
      ls_postrefundout-isinvalid = 'N'.

      SELECT SINGLE customer
      FROM z_i_vbpa
      WHERE partnerfunction = 'RG' AND sddocument = @ls_postrefund-customerorderid
      INTO @ls_postrefundout-customercode.

      IF sy-subrc NE 0.
        CLEAR  ls_postrefundout-customercode.
      ENDIF.

      SELECT  salesdocument, salesdocumentitem, taxamount , netpriceamount
         FROM i_salesdocumentitem
             WHERE salesdocument = @ls_postrefund-customerorderid
             INTO  TABLE @DATA(lt_sd_item).

      IF sy-subrc = 0.

        LOOP AT lt_sd_item ASSIGNING FIELD-SYMBOL(<lf_sd_item>).

          IF  <lf_sd_item>-taxamount NE 0.
            lv_total_net = lv_total_net + <lf_sd_item>-netpriceamount.
          ENDIF.
          lv_total_tax = lv_total_tax + <lf_sd_item>-taxamount.
        ENDLOOP.

        ls_postrefundout-taxbaseamount = lv_total_net.
      ENDIF.
      IF lv_total_tax NE 0.
        ls_postrefundout-taxcode  = 'S2'.
        ls_postrefundout-taxamount = lv_total_tax.

      ELSE.
        ls_postrefundout-taxcode  = 'S1'.
        ls_postrefundout-taxamount = 0.
      ENDIF.

    ENDIF.

    IF ls_postrefundout-isduplicate = 'N' AND ls_postrefundout-isinvalid = 'N'. "for both refund and cancel

      SELECT SINGLE FROM i_salesdocument
           FIELDS salesorganization
               WHERE salesdocument = @ls_postrefund-customerorderid
                   INTO @ls_postrefundout-companycode.
      IF sy-subrc NE 0.
        CLEAR ls_postrefundout-companycode.
      ENDIF.
      IF ls_postrefund-rmanumber IS NOT INITIAL. "returns

        SELECT SINGLE FROM i_salesdocumentitem
                 FIELDS  zz1_digiloc_sdi
                  WHERE purchaseorderbycustomer =  @ls_postrefund-rmanumber
                       INTO @ls_postrefundout-digitallocation.
        IF sy-subrc NE 0.
          CLEAR ls_postrefundout-digitallocation.
        ENDIF.
      ELSEIF ls_postrefund-cancellationid IS NOT INITIAL. "cancellation

        SELECT SINGLE FROM i_salesdocumentitem
                    FIELDS zz1_digiloc_sdi
                     WHERE salesdocument = @lv_so
                          INTO @ls_postrefundout-digitallocation.
        IF sy-subrc NE 0.
          CLEAR ls_postrefundout-digitallocation.
        ENDIF.
      ENDIF.

      IF lt_payment IS NOT INITIAL.

        SELECT paymenttype,
               cardtype,
               seqno,
               transcnfname,
               asgref,
               refkey1,
               refkey2,
               refkey3,
               doctext
          FROM z_i_otc_mapping
            FOR ALL ENTRIES IN @lt_payment
                WHERE  paymenttype = @lt_payment-paymenttype AND cardtype = @lt_payment-cardtype
                    INTO TABLE @lt_otc_mapping.
        IF sy-subrc NE 0.
          CLEAR lt_otc_mapping.
        ENDIF.


      ENDIF.

      SELECT FROM z_i_ca_parameter
           FIELDS actioncode,propname1, propertyval1, propname2, propertyval2,propname3, propertyval3,propname4, propertyval4
                WHERE ricefid = @lc_ricef_id_i0038
                     INTO TABLE @DATA(lt_param).
      IF sy-subrc = 0.

* fetch GL related parameter table entries
        DATA(lt_param_gl) = lt_param.

        IF ( ls_postrefund-sourcesystem = lc_magento ).

          DELETE lt_param_gl WHERE actioncode NE lc_action_gl_magento.

        ELSEIF ( ls_postrefund-sourcesystem = lc_sfcc ).

          DELETE lt_param_gl WHERE actioncode NE lc_action_gl_sfcc.

        ENDIF.

* fetch profit center related parameter table entries
        DATA(lt_param_pc) = lt_param.

        DELETE lt_param_pc WHERE actioncode NE lc_action_pc.

        READ TABLE lt_param_pc ASSIGNING FIELD-SYMBOL(<lf_pc>) WITH KEY propertyval1 = ls_postrefundout-companycode.
        IF sy-subrc = 0.
          ls_postrefundout-profitcenter =  <lf_pc>-propertyval2.
        ENDIF.

        SORT lt_otc_mapping BY paymenttype cardtype seqno.

        " Start of changes TM6653
        LOOP AT lt_payment ASSIGNING FIELD-SYMBOL(<lf_payment_item>).
          READ TABLE lt_param_gl ASSIGNING FIELD-SYMBOL(<lf_gl_item>) WITH KEY propertyval1 = ls_postrefundout-companycode
                                                                          propertyval2 = <lf_payment_item>-paymenttype
                                                                          propertyval3 = <lf_payment_item>-cardtype.
          IF sy-subrc = 0.
            ls_gl-paymenttype = <lf_payment_item>-paymenttype.
            ls_gl-cardtype = <lf_payment_item>-cardtype.
            ls_gl-glaccount = <lf_gl_item>-propertyval4.
          ENDIF.

          LOOP AT lt_otc_mapping ASSIGNING FIELD-SYMBOL(<lf_mapping_item>) WHERE paymenttype = <lf_payment_item>-paymenttype
                  AND cardtype = <lf_payment_item>-cardtype.

            CLEAR: lv_offset, lv_remaining.

            " Ensure the field name is in upper case
            TRANSLATE <lf_mapping_item>-transcnfname TO UPPER CASE.

            " Dynamically assign the specified component of <lf_payment_item> to a field symbol
            ASSIGN COMPONENT <lf_mapping_item>-transcnfname OF STRUCTURE <lf_payment_item> TO <lf_value>.

            IF sy-subrc = 0.
              " Now lv_value contains value of the field specified in <lf_mapping_item>-transcnfname
              lv_value = <lf_value>.
            ENDIF.

            ls_mapping-transcnfname = <lf_mapping_item>-transcnfname.


            lv_remaining = strlen( lv_value ).

            IF <lf_mapping_item>-asgref = 'X'.
              ls_mapping-asgref = lv_value.
            ELSEIF <lf_mapping_item>-doctext = 'X'.
              ls_mapping-doctext = lv_value.
            ELSE.
              IF <lf_mapping_item>-refkey1 = 'X'.
                IF lv_remaining > 0.
                  IF lv_remaining < lv_length.
                    ls_mapping-refkey1 = lv_value+lv_offset(lv_remaining).
                  ELSE.
                    ls_mapping-refkey1 = lv_value+lv_offset(lv_length).
                  ENDIF.
                  " Move the offset for the next iteration
                  lv_offset = lv_offset + lv_length.
                  " Calculate remaining length
                  lv_remaining = strlen( lv_value ) - lv_offset.
                ENDIF.
              ENDIF.
              IF <lf_mapping_item>-refkey2 = 'X'.
                IF lv_remaining > 0.
                  IF lv_remaining < lv_length.
                    ls_mapping-refkey2 = lv_value+lv_offset(lv_remaining).
                  ELSE.
                    ls_mapping-refkey2 = lv_value+lv_offset(lv_length).
                  ENDIF.
                  " Move the offset for the next iteration
                  lv_offset = lv_offset + lv_length.
                  " Calculate remaining length
                  lv_remaining = strlen( lv_value ) - lv_offset.
                ENDIF.
              ENDIF.
              IF <lf_mapping_item>-refkey3 = 'X'.
                IF lv_remaining > 0.
                  ls_mapping-refkey3 = lv_value+lv_offset(lv_remaining).
                ENDIF.
              ENDIF.
            ENDIF.

            APPEND ls_mapping TO lt_mapping.
            CLEAR ls_mapping.

          ENDLOOP.

          ls_gl-mapping = lt_mapping.
          APPEND ls_gl TO lt_gl.
          CLEAR: ls_gl, lt_mapping.

        ENDLOOP.
        " END of changes TM6653
      ENDIF.
    ENDIF.

    result = VALUE #( (  %cid = keys[ 1 ]-%cid
    %param = VALUE #( gl = CORRESPONDING #(  lt_gl )
                      profitcenter =  ls_postrefundout-profitcenter
                      companycode = ls_postrefundout-companycode
                      digitallocation = ls_postrefundout-digitallocation
                      isduplicate = ls_postrefundout-isduplicate
                      isinvalid =  ls_postrefundout-isinvalid
                      customercode = ls_postrefundout-customercode
                      taxamount = ls_postrefundout-taxamount
                      taxbaseamount = ls_postrefundout-taxbaseamount
                      taxcode = ls_postrefundout-taxcode ) )  ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_post_refund DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_post_refund IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
