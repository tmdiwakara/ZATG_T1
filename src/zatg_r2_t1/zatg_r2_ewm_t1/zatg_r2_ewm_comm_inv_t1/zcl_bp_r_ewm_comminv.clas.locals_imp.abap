CLASS lhc_cominv DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR cominv
        RESULT result,
      checkandcreateinv FOR MODIFY
        IMPORTING keys FOR ACTION cominv~checkandcreateinv RESULT result,
      printforms FOR MODIFY
        IMPORTING keys FOR ACTION cominv~printforms RESULT result.
ENDCLASS.

CLASS lhc_cominv IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD checkandcreateinv.
    DATA: lt_inputdata    TYPE TABLE OF z_a_ewm_delv_check,
          lt_err_msg      TYPE TABLE OF z_a_ewm_invoice_out,
          ls_err_msg      TYPE z_a_ewm_invoice_out,
          lv_packlist     TYPE z_c_ewm_packlist,
          lt_creat_cominv TYPE TABLE FOR CREATE z_c_ewm_comminv,
          lv_comm_inv     TYPE z_c_ewm_comminv,
          lt_ewm_packlist TYPE TABLE OF z_r_ewm_packlist,
          lt_vbeln        TYPE TABLE OF vbeln_vl,
          lv_comminv      TYPE z_c_ewm_comminv,
          lt_comminv_upd  TYPE TABLE FOR UPDATE z_c_ewm_comminv,
          lv_today        TYPE d,
          lt_creat_packlist TYPE TABLE FOR CREATE z_c_ewm_packlist.


    lt_inputdata = CORRESPONDING #( keys[ 1 ]-%param-delvlines ).
    IF lt_inputdata IS NOT INITIAL.
      DELETE lt_inputdata WHERE orderno IS INITIAL.
    ENDIF.
    DATA(lv_prefix) = VALUE #( keys[ 1 ]-%param-invoiceprefix OPTIONAL ).
    DATA(lv_invoiceno) = VALUE #( keys[ 1 ]-%param-invoiceno OPTIONAL ).

    IF lv_invoiceno IS INITIAL.
      IF lv_prefix IS INITIAL OR lt_inputdata IS INITIAL.
        ls_err_msg-status = 'E'.
        ls_err_msg-message = 'Enter valid input to proceed'.
        result = VALUE #( ( %cid = keys[ 1 ]-%cid  %param = ls_err_msg ) ).
        RETURN.
      ENDIF.
      lt_vbeln = VALUE #(  FOR ls_del IN lt_inputdata ( ls_del-orderno ) ).

      zcl_ewm_commercial_inv_help=>validate_delivery(  EXPORTING it_delv = lt_vbeln
                                                         IMPORTING et_err_delv = DATA(lt_err_delv) ).
      IF lt_err_delv IS NOT INITIAL.
        lt_err_msg = VALUE #( FOR ls_msg IN lt_err_delv ( status = ls_msg-status
                                                          orderno = ls_msg-vbeln
                                                          message = ls_msg-msg ) ).

        result = VALUE #(  FOR ls_errorlist_new IN lt_err_msg
              ( %cid = keys[ 1 ]-%cid
                %param = ls_errorlist_new )   )   .
      ENDIF.

      IF NOT line_exists(  lt_err_msg[ status = 'E' ] ).

        zcl_ewm_commercial_inv_help=>generate_invoice_no( EXPORTING iv_prefix = lv_prefix
                                                            IMPORTING ev_invoiceno = DATA(lv_new_invoiceno) ).
        IF lv_new_invoiceno IS NOT INITIAL.
          SELECT DISTINCT a~deliverydocument, a~plant, b~shiptoparty  FROM i_deliverydocumentitem AS a
          INNER JOIN i_deliverydocument AS b ON b~deliverydocument = a~deliverydocument
          FOR ALL ENTRIES IN @lt_vbeln
          WHERE a~deliverydocument = @lt_vbeln-table_line
           INTO TABLE @DATA(lt_dlv).
          IF sy-subrc EQ 0.

            LOOP AT lt_dlv INTO DATA(ls_dlv).
              APPEND INITIAL LINE TO lt_creat_packlist ASSIGNING FIELD-SYMBOL(<lf_create_record>).
              <lf_create_record> = CORRESPONDING #( lv_packlist CHANGING CONTROL ).
              <lf_create_record>-invoiceno = lv_new_invoiceno.
              <lf_create_record>-orderno = ls_dlv-deliverydocument.
              <lf_create_record>-fromloc = ls_dlv-plant.
              <lf_create_record>-toloc = |{ ls_dlv-shiptoparty ALPHA = OUT }|.
              <lf_create_record>-gewei = 'KG'.
              <lf_create_record>-voleh = 'KG'.
              <lf_create_record>-meabm = 'CM'.
            ENDLOOP.

            MODIFY ENTITY z_c_ewm_packlist
                    CREATE
                    AUTO FILL CID SET FIELDS WITH lt_creat_packlist  MAPPED DATA(ls_res)
                    FAILED DATA(ls_fail)
                    REPORTED DATA(ls_rep).


            IF ls_fail IS NOT INITIAL.
              lt_err_msg = VALUE #( FOR ls_msg IN lt_err_delv ( status = ls_msg-status
                                                          orderno = ls_msg-vbeln
                                                          message = ls_msg-msg ) ).
              result = VALUE #(  FOR ls_errorlist_new IN lt_err_msg
                                  ( %cid = keys[ 1 ]-%cid
                                    %param = ls_errorlist_new )   )   .
            ELSE.


              lt_ewm_packlist = CORRESPONDING #( lt_creat_packlist ).
              zcl_ewm_commercial_inv_help=>get_commercial_invoice_det( EXPORTING iv_invoiceno = lv_new_invoiceno
                                                                                 it_ewm_packlist = lt_ewm_packlist
                                                                       IMPORTING es_invoicehead = DATA(ls_invoicehead)
                                                                                 et_invoiceitem = DATA(lt_invoiceitem) ).
              lv_today = cl_abap_context_info=>get_system_date( ).
              LOOP AT lt_invoiceitem INTO DATA(ls_item).
                APPEND INITIAL LINE TO lt_creat_cominv ASSIGNING FIELD-SYMBOL(<lf_create_com>).
                <lf_create_com> = CORRESPONDING #( lv_comm_inv CHANGING CONTROL ).
                <lf_create_com>-invoiceno = lv_new_invoiceno.
                <lf_create_com>-invoicedate = lv_today.
                <lf_create_com>-seqno = ls_item-seq_no.
                <lf_create_com>-boenum = ls_item-boe_num.
                <lf_create_com>-article = ls_item-article.
                <lf_create_com>-articledesc = ls_item-article_desc.
                <lf_create_com>-prodregno  = ls_item-prod_reg_no.
                <lf_create_com>-exporthscode  = ls_item-export_hscode.
                <lf_create_com>-importhscode  = ls_item-import_hscode.
                <lf_create_com>-hscodedescen  = ls_item-hscode_desc_en.
                <lf_create_com>-hscodedescar  = ls_item-hscode_desc_ar.
                <lf_create_com>-unitprice  = ls_item-unit_price.
                <lf_create_com>-totalvalaed  = ls_item-total_val_aed.
                <lf_create_com>-curr = 'AED'.
                <lf_create_com>-vpn = ls_item-vpn.
                <lf_create_com>-barcode = ls_item-barcode.
                <lf_create_com>-qty = ls_item-qty.
                <lf_create_com>-coo = ls_item-coo.
                <lf_create_com>-brand = ls_item-brand.
                <lf_create_com>-consigneename = ls_invoicehead-consignee_name.
                <lf_create_com>-consigneeaddrs = ls_invoicehead-consignee.
                <lf_create_com>-shippername = ls_invoicehead-shipper_name.
                <lf_create_com>-shipperaddr = ls_invoicehead-shipper_addr.
                <lf_create_com>-shipto = ls_invoicehead-shipto.
                <lf_create_com>-contact = ls_invoicehead-contact.
                <lf_create_com>-contactno = ls_invoicehead-contact_no.
                <lf_create_com>-incoterm = ls_invoicehead-incoterm.
                <lf_create_com>-reforderno = ls_invoicehead-reforder_no.
                <lf_create_com>-sumqty = ls_invoicehead-sum_qty.
                <lf_create_com>-totweight = ls_invoicehead-tot_weight.
                <lf_create_com>-totcarton = ls_invoicehead-tot_carton.
                <lf_create_com>-totpiece = ls_invoicehead-tot_piece.

              ENDLOOP.

              IF lt_creat_cominv IS NOT INITIAL.

                MODIFY ENTITY z_c_ewm_comminv
                     CREATE
                     AUTO FILL CID SET FIELDS WITH lt_creat_cominv MAPPED DATA(ls_res2)
                     FAILED DATA(ls_fail2)
                     REPORTED DATA(ls_rep2).
                IF ls_fail2 IS NOT INITIAL.

                  result = VALUE #(  ( %cid = keys[ 1 ]-%cid
                          %param = VALUE #(  status = 'E' message = 'Error during record creation' ) )   )   .
                ENDIF.
              ENDIF.
            ENDIF.


            APPEND VALUE #( %cid = keys[ 1 ]-%cid
                    %param = VALUE #(  status = 'S' message = 'Success' invoiceno = lv_new_invoiceno ) )  TO result.
*            result = VALUE #(  ( %cid = keys[ 1 ]-%cid
*                    %param = VALUE #(  status = 'S' message = 'Success' invoiceno = lv_new_invoiceno ) )   )   .
          ENDIF.

        ENDIF.
      ENDIF.

    ELSE.

      DATA(ls_param) = VALUE #( keys[ 1 ]-%param OPTIONAL ).
      IF ls_param IS NOT INITIAL.

        READ ENTITIES OF z_c_ewm_comminv
        ENTITY cominv
        FIELDS ( invoiceno consigneename consigneeaddrs contact contactno shipto  ) WITH CORRESPONDING #( keys )
        RESULT DATA(lt_result_data).

        SELECT invoiceno,
               invoicedate,
          seqno, consigneename,
              consigneeaddrs,
              contact,
              contactno,
              shipto FROM z_c_ewm_comminv WHERE invoiceno = @lv_invoiceno  INTO TABLE @DATA(lt_comminv).
        IF sy-subrc EQ 0.

*          LOOP AT lt_comminv INTO DATA(ls_cominv).
*            APPEND INITIAL LINE TO lt_comminv_upd ASSIGNING FIELD-SYMBOL(<lf_upd_record>).
*            <lf_upd_record> = CORRESPONDING #( lv_comminv CHANGING CONTROL ).
*            <lf_upd_record> =  CORRESPONDING #( ls_cominv ).
*
*            IF ls_param-consigneename IS NOT INITIAL.
*              <lf_upd_record>-consigneename = ls_param-consigneename.
*            ENDIF.
*
*            IF ls_param-consigneeaddrs IS NOT INITIAL.
*              <lf_upd_record>-consigneeaddrs = ls_param-consigneeaddrs.
*            ENDIF.
*
*            IF ls_param-deliveryaddrs IS NOT INITIAL.
*              <lf_upd_record>-shipto = ls_param-deliveryaddrs.
*            ENDIF.
*
*            IF ls_param-contact IS NOT INITIAL.
*              <lf_upd_record>-contact = ls_param-contact.
*            ENDIF.
*
*            IF ls_param-contactno IS NOT INITIAL.
*              <lf_upd_record>-contactno = ls_param-contactno.
*            ENDIF.
*
*            <lf_upd_record>-%control-consigneename = if_abap_behv=>mk-on.
*            <lf_upd_record>-%control-consigneeaddrs = if_abap_behv=>mk-on.
*            <lf_upd_record>-%control-shipto = if_abap_behv=>mk-on.
*            <lf_upd_record>-%control-contact = if_abap_behv=>mk-on.
*            <lf_upd_record>-%control-contactno = if_abap_behv=>mk-on.
*          ENDLOOP.

          MODIFY ENTITIES OF z_c_ewm_comminv
            ENTITY cominv
            UPDATE FIELDS ( consigneename consigneeaddrs shipto contact contactno )                   " << narrow field list
            WITH VALUE #(
              FOR ls_cinv IN lt_comminv
              ( %key-invoiceno = ls_cinv-invoiceno
                %key-invoicedate = ls_cinv-invoicedate
                %key-seqno = ls_cinv-seqno
                consigneename = ls_param-consigneename
                consigneeaddrs = ls_param-consigneeaddrs
                contact = ls_param-contact
                contactno = ls_param-contactno
                shipto = ls_param-DeliveryAddrs
                %control-consigneename = if_abap_behv=>mk-on
                %control-consigneeaddrs = if_abap_behv=>mk-on
                %control-shipto = if_abap_behv=>mk-on
                %control-contact = if_abap_behv=>mk-on
                %control-contactno = if_abap_behv=>mk-on ) )

*          MODIFY ENTITY z_c_ewm_comminv
*          UPDATE SET FIELDS WITH
*          lt_comminv_upd
          MAPPED DATA(ls_res1)
              FAILED DATA(ls_fail1)
              REPORTED DATA(ls_rep1).
          IF ls_res1 IS INITIAL.
            result = VALUE #(  ( %cid = keys[ 1 ]-%cid
                              %param = VALUE #(  status = 'S' message = 'Success' invoiceno = lv_invoiceno  ) )   ) .
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD printforms.
    DATA: ls_param TYPE z_a_ewm_form_output.

    DATA(lv_invoiceno) = VALUE #( keys[ 1 ]-%param-invoiceno OPTIONAL ).
    zcl_ewm_commercial_inv_help=>trigger_forms( EXPORTING iv_invoiceno = lv_invoiceno
                                                   IMPORTING ev_pdf_pl = DATA(lv_pdf_pl)
                                                              ev_pdf_ci = DATA(lv_pdf_ci) ).


    IF lv_pdf_pl IS NOT INITIAL AND lv_pdf_ci IS NOT INITIAL.

      result = VALUE #( ( %cid = keys[ 1 ]-%cid %param-filestreamci = lv_pdf_ci %param-filestreampl = lv_pdf_pl )  ).

    ENDIF.

  ENDMETHOD.

ENDCLASS.
