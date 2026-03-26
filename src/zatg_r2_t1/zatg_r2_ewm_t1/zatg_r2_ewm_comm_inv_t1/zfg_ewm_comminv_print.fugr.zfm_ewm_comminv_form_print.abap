FUNCTION zfm_ewm_comminv_form_print.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_INVOICENO) TYPE  ZEWMINVNO
*"  EXPORTING
*"     VALUE(EV_PDF_PL) TYPE  XSTRING
*"     VALUE(EV_PDF_CI) TYPE  XSTRING
*"----------------------------------------------------------------------
  DATA: lt_packlist  TYPE zewmpacklist_tab,
        lv_totval    TYPE p LENGTH 15 DECIMALS 3,
        lv_sumqty    TYPE p LENGTH 15 DECIMALS 3,
        lv_qty       TYPE lfimg,
        lv_carton    TYPE zewmcarton,
        lv_weight    TYPE brgew_15,
        lt_comm_item TYPE zewmcomminv_item_tab,
        ls_comm_head TYPE zewmcomminv_head_s.

* Get company logo
  zcl_ewm_commercial_inv_help=>get_logo( IMPORTING ev_comp_logo  = DATA(lv_comp_logo) ).

* Get Packlist entries
  SELECT * FROM z_c_ewm_packlist
    WHERE invoiceno = @iv_invoiceno
     INTO TABLE @DATA(lt_pl_data).
  IF sy-subrc EQ 0.
    CLEAR : lv_qty, lv_weight, lv_carton.

    LOOP AT lt_pl_data ASSIGNING FIELD-SYMBOL(<lf_pl>).
      APPEND INITIAL LINE TO lt_packlist ASSIGNING FIELD-SYMBOL(<lf_packlist>).
      <lf_packlist> = CORRESPONDING #( <lf_pl> ).
      <lf_packlist>-invoice_no = <lf_pl>-invoiceno.
      <lf_packlist>-order_no = <lf_pl>-orderno.
      <lf_packlist>-from_loc = <lf_pl>-fromloc.
      <lf_packlist>-to_loc = <lf_pl>-toloc.
      <lf_packlist>-tot_qty = <lf_pl>-totqty.
      <lf_packlist>-meins = <lf_pl>-meins.
      <lf_packlist>-no_of_cartons = <lf_pl>-noofcartons.
      <lf_packlist>-gross_weight = <lf_pl>-grossweight.
      lv_qty = lv_qty + <lf_pl>-totqty.
      lv_weight = lv_weight + <lf_pl>-volum.
      lv_carton = lv_carton + <lf_pl>-noofcartons.
    ENDLOOP.
    CONDENSE: lv_carton.

    IF lt_packlist IS NOT INITIAL.
      zcl_ewm_commercial_inv_help=>generate_packlist_form( EXPORTING iv_logo = lv_comp_logo
                                        it_packlist = lt_packlist
                             IMPORTING ev_pdf_string = ev_pdf_pl ).
    ENDIF.

  ENDIF.

* Get commercial Invoice list
  SELECT * FROM z_c_ewm_comminv
   WHERE invoiceno = @iv_invoiceno
    INTO TABLE @DATA(lt_cominv_data).
  IF sy-subrc EQ 0.

    CLEAR: lv_totval, lv_sumqty.

    LOOP AT lt_cominv_data ASSIGNING FIELD-SYMBOL(<lf_ci>).
      APPEND INITIAL LINE TO lt_comm_item ASSIGNING FIELD-SYMBOL(<lf_cominv>).
      <lf_cominv> = CORRESPONDING #( <lf_ci> ).
      <lf_cominv>-seq_no =  <lf_ci>-seqno.
      <lf_cominv>-boe_num = <lf_ci>-boenum.
      <lf_cominv>-article_desc = <lf_ci>-articledesc.
      <lf_cominv>-prod_reg_no = <lf_ci>-prodregno.
      <lf_cominv>-export_hscode = <lf_ci>-exporthscode.
      <lf_cominv>-import_hscode = <lf_ci>-importhscode.
      <lf_cominv>-hscode_desc_en = <lf_ci>-hscodedescen.
      <lf_cominv>-hscode_desc_ar = <lf_ci>-hscodedescar.
      <lf_cominv>-unit_price = <lf_ci>-unitprice.
      <lf_cominv>-total_val_aed = <lf_ci>-totalvalaed.
      lv_totval += <lf_cominv>-total_val_aed.
      lv_sumqty += <lf_ci>-qty.
    ENDLOOP.

    DATA(ls_com_data) = VALUE #( lt_cominv_data[ 1 ] OPTIONAL ).
    IF ls_com_data IS NOT INITIAL.

      ls_comm_head = VALUE #( sum_val_aed  = lv_totval              invoice_no     = <lf_ci>-invoiceno
                              invoice_date = <lf_ci>-invoicedate    shipper_name   = <lf_ci>-shippername
                              shipper_addr = <lf_ci>-shipperaddr    consignee_name = <lf_ci>-consigneename
                              consignee    = <lf_ci>-consigneeaddrs contact        = <lf_ci>-contact
                              contact_no   =  <lf_ci>-contactno     shipto         = <lf_ci>-shipto
                              reforder_no  = <lf_ci>-reforderno     incoterm       = <lf_ci>-incoterm
                              sum_qty      = lv_sumqty              tot_weight     = lv_weight
                              tot_carton   = ceil( lv_carton )      tot_piece      = ceil( lv_qty ) ).
      CONDENSE: ls_comm_head-tot_piece.

    ENDIF.

    IF lt_comm_item IS NOT INITIAL.
      zcl_ewm_commercial_inv_help=>generate_commercial_inv_form( EXPORTING iv_logo = lv_comp_logo
                                                                           is_cominv_header = ls_comm_head
                                                                           it_cominv_items = lt_comm_item
                                                                 IMPORTING ev_pdf_string = ev_pdf_ci ).
    ENDIF.

  ENDIF.

ENDFUNCTION.
