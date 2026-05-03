*&---------------------------------------------------------------------*
*& Class ZBP_R_OTC_OUNASSPURORD                                        *
*&---------------------------------------------------------------------*
*& Title        :  OUNASS Customer wishlist convert to Intra-Comp STO / Inter-Comp STO / Consignment PO
*& Item Ref     :  OTC-IB-I0017
*& Date         :  30/09/2025
*& Author       :  Vignesh Jayabal / TM6703
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
CLASS lsc_z_r_otc_ounasspurord DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_ounasspurord IMPLEMENTATION.

  METHOD save_modified.

    TYPES:BEGIN OF lty_pur_grp,
            reqno        TYPE zreqno,
            ebelp        TYPE ebelp,
            ekgrp        TYPE ekgrp,
            werks        TYPE werks_d,
            matnr        TYPE matnr,
            qty          TYPE kwmeng,
            price        TYPE kbetr,
            frm_plant    TYPE werks_d,
            to_plant     TYPE werks_d,
            exp_dc_date  TYPE bedat,
            inc_upcharge TYPE zinvtype,
          END OF lty_pur_grp,

          BEGIN OF lty_error,
            message TYPE string,
          END OF lty_error.


    DATA:lt_error   TYPE STANDARD TABLE OF lty_error,
         ls_error   TYPE lty_error,
         ls_err_msg TYPE lty_error.
    DATA:lt_podet TYPE STANDARD TABLE OF lty_pur_grp,
         ls_podet TYPE  lty_pur_grp.
    DATA lt_podata_created TYPE zptpbulkpocreate_t.
    DATA ls_podata_created TYPE zptpbulkpocreate_s.
    DATA lt_podata TYPE zptpbulkpocreate_t.
    DATA ls_podata TYPE zptpbulkpocreate_s.
    DATA lv_po_item_counter TYPE i.
    DATA ls_poheaderdata TYPE zptppoheader_s.
    DATA ls_poheaderdata_x TYPE zptppoheader_x_s.
    DATA ls_poitemdata TYPE zptppoitem_s.
    DATA ls_poitemdata_x TYPE zptppoitem_x_s .
    DATA ls_poconddata TYPE zotcpocond_s.
    DATA ls_poconddata_x TYPE zotcpocond_x_s.
    DATA ls_poheadertxt TYPE zotcpoheadertxt.
    DATA(lv_invaliddata) = abap_false.
    DATA ls_item_tab TYPE zotcounassitem.
    DATA ls_head_tab TYPE zotcounassheader.
    DATA lt_update TYPE TABLE FOR UPDATE z_r_otc_ounasspurord.
    DATA(lo_pohandler) = zcl_ptp_po_create_handler=>get_epo_handler(  ).
    DATA: lv_para_doc_type TYPE esart,
          lv_matnr         TYPE c LENGTH 18.


    DATA(lt_item) = create-z_i_ounasspurorditem.
    DATA(lt_hdet) = create-z_r_otc_ounasspurord.
    DATA(lv_from_loc) = lt_hdet[ 1 ]-fromloc.
    DATA(lv_to_loc) = lt_hdet[ 1 ]-toloc.

    IF lt_item IS NOT INITIAL.
      SELECT matnr,werks, ekgrp FROM z_i_ptp_marc_ext
       FOR ALL ENTRIES IN @lt_item
       WHERE matnr EQ @lt_item-itemmat
       INTO TABLE @DATA(lt_marc).
      IF sy-subrc NE 0.
        CLEAR lt_marc.
      ENDIF.

      SELECT matnr,bwkey,verpr,currency FROM z_i_otc_mbew
      FOR ALL ENTRIES IN @lt_item
      WHERE matnr EQ @lt_item-itemmat
      AND bwkey EQ @lv_from_loc
      INTO TABLE @DATA(lt_mbew).
      IF sy-subrc NE 0.
        CLEAR lt_mbew.
      ENDIF.

      SELECT material FROM z_i_otc_mara
      FOR ALL ENTRIES IN @lt_item
      WHERE material EQ @lt_item-itemmat
      INTO TABLE @DATA(lt_mara).
      IF sy-subrc NE 0.
        CLEAR lt_mara.
      ENDIF.

    ENDIF.


    SELECT SINGLE plant FROM i_plant
     WHERE plant EQ @lv_from_loc
     INTO @DATA(lv_frm_plant).
    IF sy-subrc NE 0.
      DATA(lv_frm_error) = 'Invalid From location ID'.
    ENDIF.


    SELECT SINGLE plant FROM i_plant
       WHERE plant EQ @lv_to_loc
       INTO @DATA(lv_to_plant).
    IF sy-subrc NE 0.
      DATA(lv_to_error) = 'Invalid To location ID'.
    ENDIF.

    SELECT SINGLE  bukrs FROM z_i_otc_t001k
    WHERE bwkey EQ @lv_from_loc
    INTO @DATA(lv_from_cc).
    IF sy-subrc NE 0.
      CLEAR lv_from_cc.
    ENDIF.


    SELECT SINGLE  bukrs FROM z_i_otc_t001k
    WHERE bwkey EQ @lv_to_loc
    INTO @DATA(lv_to_cc).
    IF sy-subrc NE 0.
      CLEAR lv_to_cc.
    ENDIF.


*Select Purchasing group from Parameter table
    SELECT ricef_id,
           prop_name1,
           property_val1
    FROM zca_parameter
    WHERE ricef_id = 'OTC-IB-I0017'
    AND   prop_name1 = 'EKGRP'
    INTO TABLE @DATA(lt_param)
    UP TO 1 ROWS.

    IF sy-subrc = 0.
      TRY.
          DATA(ls_param) = lt_param[ 1 ].
        CATCH cx_sy_itab_line_not_found.
      ENDTRY.
    ENDIF.

    LOOP AT lt_item ASSIGNING FIELD-SYMBOL(<lf_item>).

      READ TABLE create-z_r_otc_ounasspurord INTO DATA(ls_header) WITH KEY entity COMPONENTS reqno = <lf_item>-reqno.
      IF sy-subrc EQ 0.
        READ TABLE lt_marc INTO DATA(ls_marc) WITH KEY matnr = <lf_item>-itemmat
                                                      werks = ls_header-toloc .
        IF sy-subrc EQ 0.
          ls_podet-reqno = ls_header-reqno.
          ls_podet-frm_plant = ls_header-fromloc.
          ls_podet-to_plant = ls_header-toloc.
          ls_podet-exp_dc_date = ls_header-expdcdate.
          ls_podet-ekgrp = 'Z69'.


          ls_podet-reqno = <lf_item>-reqno.
          ls_podet-matnr = <lf_item>-itemmat.
          ls_podet-qty = <lf_item>-reqqty.
          ls_podet-price = <lf_item>-tsfprice.
          ls_podet-inc_upcharge = <lf_item>-incupcharge.
          APPEND ls_podet TO lt_podet.
          CLEAR:ls_header.
        ELSE.
          ls_err_msg-message = 'Item not ranged to TO LOC'.
          CONCATENATE ls_error-message ls_err_msg-message INTO ls_error-message.
        ENDIF.

      ENDIF.

    ENDLOOP.

    LOOP AT lt_podet ASSIGNING FIELD-SYMBOL(<lf_podet>)
      GROUP BY ( ekgrp = <lf_podet>-ekgrp reqno = <lf_podet>-reqno  )
      INTO DATA(lt_podatagroup).

      CLEAR : lv_po_item_counter,
              ls_podata-po_item ,
              ls_podata-po_itemx .

      LOOP AT GROUP lt_podatagroup ASSIGNING FIELD-SYMBOL(<lf_poline_in_group>).
        CLEAR :  ls_poitemdata , ls_poitemdata_x, lv_matnr, ls_poconddata, ls_poconddata_x .                     .
        lv_po_item_counter = lv_po_item_counter + 10 .
        <lf_poline_in_group>-ebelp = lv_po_item_counter.

        ls_poitemdata = CORRESPONDING #( <lf_poline_in_group> ).

        READ TABLE lt_mara INTO DATA(ls_mara) WITH KEY material = <lf_poline_in_group>-matnr.
        IF sy-subrc NE 0.
          ls_err_msg-message = 'Invalid Item'.
          CONCATENATE ls_error-message ls_err_msg-message INTO ls_error-message.
        ENDIF.
        READ TABLE lt_marc INTO ls_marc WITH KEY matnr = <lf_poline_in_group>-matnr
                                                 werks = <lf_poline_in_group>-frm_plant.
        IF sy-subrc NE 0.
          ls_err_msg-message = 'Item not ranged to FROM LOC'.
          CONCATENATE ls_error-message ls_err_msg-message INTO ls_error-message.
        ENDIF.

        lv_matnr = <lf_poline_in_group>-matnr.

        DATA(lv_con_qty) =   lo_pohandler->get_atp_check( EXPORTING iv_matnr = lv_matnr
                                         iv_werks = <lf_poline_in_group>-frm_plant
                                          ).
        IF lv_con_qty GE <lf_poline_in_group>-qty.
          DATA(lv_req_qty) = <lf_poline_in_group>-qty.
        ELSE.
          lv_req_qty = lv_con_qty.
        ENDIF.

        IF lv_con_qty LT lv_req_qty.
          ls_err_msg-message = 'Not Enough SOH to fulfill the request'.
          CONCATENATE ls_error-message ls_err_msg-message INTO ls_error-message.
        ENDIF.
        APPEND ls_error TO lt_error.
        CLEAR:ls_error.

        ls_poitemdata = VALUE #( BASE ls_poitemdata
           po_item       = lv_po_item_counter "10  " Item number
           material      = <lf_poline_in_group>-matnr" Material Number
           plant         = <lf_poline_in_group>-to_plant
            quantity      = lv_req_qty
         ).

        APPEND ls_poitemdata TO ls_podata-po_item.



        ls_poitemdata_x-po_item  = lv_po_item_counter .
        ls_poitemdata_x-po_itemx  = abap_true .
        ls_poitemdata_x-material = abap_true .
        ls_poitemdata_x-plant    = abap_true .
        ls_poitemdata_x-quantity    = abap_true .

        APPEND ls_poitemdata_x TO ls_podata-po_itemx.

        IF sy-tabix = 1.
          CLEAR : ls_podata-po_header,
                  ls_podata-po_headerx,
                  ls_poheaderdata ,
                  ls_poheaderdata_x.
          " Get Header Data
          ls_poheaderdata = CORRESPONDING #( <lf_poline_in_group> ).

          IF lv_from_cc EQ lv_to_cc.
            lv_para_doc_type = 'ZUB'.
          ELSE.
            lv_para_doc_type = 'ZINT'.
          ENDIF.

          ls_poheaderdata-comp_code    = lv_to_cc." Company Code
          ls_poheaderdata-purch_org    = 'Z001'.
          ls_poheaderdata-pur_group    = <lf_poline_in_group>-ekgrp.
          ls_poheaderdata-doc_type     = lv_para_doc_type .
          ls_poheaderdata-suppl_plnt   = <lf_poline_in_group>-frm_plant.
          ls_poheaderdata-suppl_vend   = |{  <lf_poline_in_group>-frm_plant ALPHA = IN }|.
          IF lv_para_doc_type EQ 'ZINT'.
            ls_poheaderdata-vendor   = |{  <lf_poline_in_group>-frm_plant ALPHA = IN }|.
          ENDIF.
          ls_poheaderdata-ext_ref      = <lf_poline_in_group>-reqno .
          ls_poheaderdata-doc_date     = cl_abap_context_info=>get_system_date( ).
          ls_podata-po_header = ls_poheaderdata.

          ls_poheaderdata_x-comp_code  = abap_true .
          ls_poheaderdata_x-purch_org  = abap_true .
          ls_poheaderdata_x-pur_group  = abap_true .
          ls_poheaderdata_x-doc_type   = abap_true .
          ls_poheaderdata_x-suppl_plnt = abap_true.
          ls_poheaderdata_x-suppl_vend = abap_true.
          ls_poheaderdata_x-vendor     = abap_true .
*          ls_poheaderdata_x-creat_date = abap_true .
          ls_poheaderdata_x-ext_ref    = abap_true .
          ls_poheaderdata_x-doc_date     = abap_true.
          ls_podata-po_headerx         = ls_poheaderdata_x .

          ls_poheadertxt-text_line = <lf_poline_in_group>-reqno.
          APPEND CORRESPONDING #( ls_poheadertxt ) TO ls_podata-po_headertxt.


          IF lv_para_doc_type EQ 'ZINT' AND <lf_poline_in_group>-price IS NOT INITIAL.
            READ TABLE lt_mbew INTO DATA(ls_mbew) WITH KEY matnr = <lf_poline_in_group>-matnr
                                                             bwkey = <lf_poline_in_group>-frm_plant.
            ls_poconddata-itm_number = lv_po_item_counter.
            ls_poconddata-condtype = 'ZPPR'.
            ls_poconddata-cond_value = <lf_poline_in_group>-price.
            ls_poconddata-conbaseval = <lf_poline_in_group>-price.
            ls_poconddata-currency = ls_mbew-currency.
            ls_poconddata-currency_iso = ls_mbew-currency.
            ls_poconddata-change_id = 'I'.
            APPEND CORRESPONDING #( ls_poconddata )  TO ls_podata-po_cond.


            ls_poconddata_x-itm_numberx = lv_po_item_counter.
            ls_poconddata_x-cond_type = abap_true.
            ls_poconddata_x-cond_value = abap_true.
            ls_poconddata_x-conbaseval = abap_true.
            ls_poconddata_x-currency = abap_true.
            ls_poconddata_x-currency_iso = abap_true.
            ls_poconddata_x-change_id = abap_true.
            APPEND CORRESPONDING #( ls_poconddata_x ) TO ls_podata-po_condx.

          ELSEIF lv_para_doc_type EQ 'ZINT' AND <lf_poline_in_group>-price IS INITIAL.
            READ TABLE lt_mbew INTO ls_mbew WITH KEY matnr = <lf_poline_in_group>-matnr
                                                           bwkey = <lf_poline_in_group>-frm_plant.
            IF sy-subrc EQ 0.
              ls_poconddata-itm_number = lv_po_item_counter.
              ls_poconddata-condtype = 'ZPPR'.
              ls_poconddata-cond_value = ls_mbew-verpr.
              ls_poconddata-conbaseval = ls_mbew-verpr.
              ls_poconddata-currency = ls_mbew-currency.
              ls_poconddata-currency_iso = ls_mbew-currency.
              ls_poconddata-change_id = 'I'.
              APPEND CORRESPONDING #( ls_poconddata ) TO ls_podata-po_cond.

              ls_poconddata_x-itm_numberx = lv_po_item_counter.
              ls_poconddata_x-cond_type = abap_true.
              ls_poconddata_x-cond_value = abap_true.
              ls_poconddata_x-conbaseval = abap_true.
              ls_poconddata_x-currency = abap_true.
              ls_poconddata_x-currency_iso = abap_true.
              ls_poconddata_x-change_id = abap_true.
              APPEND CORRESPONDING #( ls_poconddata_x ) TO ls_podata-po_condx.
            ENDIF.

            IF lv_para_doc_type EQ 'ZINT' AND <lf_poline_in_group>-inc_upcharge EQ 'N'.
*              ls_poconddata-itm_number = lv_po_item_counter.
**              ls_poconddata-cond_type = 'ZVST'.
**              ls_poconddata-cond_value = '0.00'.
**              ls_poconddata-cond_type = 'ZMRK'.
**              ls_poconddata-cond_value = '0.00'.
**              ls_poconddata-cond_type = 'ZM01'.
**              ls_poconddata-cond_value = '0.00'.
*              APPEND ls_poconddata TO ls_podata-po_cond.
*
*              ls_poconddata_x-itm_numberx = lv_po_item_counter.
*              ls_poconddata_x-cond_type = abap_true.
*              ls_poconddata_x-cond_value = abap_true.
*              APPEND ls_poconddata_x TO ls_podata-po_condx.
            ENDIF.
          ENDIF.

        ENDIF.


      ENDLOOP.

      IF ls_podata IS NOT INITIAL.
        APPEND ls_podata TO lt_podata.

      ELSE.
        lv_invaliddata = abap_false.
      ENDIF.

    ENDLOOP.

    IF lv_invaliddata = abap_false.
      lo_pohandler->set_po_data( io_po_orders = lt_podata ).
      lo_pohandler->create_pos(  ).
      lo_pohandler->get_createdpodata( RECEIVING ro_po_orders = lt_podata_created ).
    ENDIF.

    IF lt_podata_created IS NOT INITIAL .
*      CLEAR :ls_errorline ,lv_error_file  .
      LOOP AT lt_podata_created INTO ls_podata_created .
        LOOP AT ls_podata_created-po_item ASSIGNING FIELD-SYMBOL(<lf_poitem>).
*          CLEAR : ls_podataall.
          READ TABLE lt_podet INTO ls_podet WITH KEY reqno = ls_podata_created-po_header-ext_ref
                                                      ekgrp = ls_podata_created-po_header-pur_group
                                                       matnr = <lf_poitem>-material .
          IF sy-subrc = 0 .

            READ TABLE lt_hdet INTO DATA(ls_head) WITH KEY entity COMPONENTS
                                   reqno = ls_podata_created-po_header-ext_ref .
            IF sy-subrc EQ 0.
              ls_head_tab-reqno = ls_podata_created-po_header-ext_ref.
              ls_head_tab-po_num = ls_podata_created-po_header-po_number.
              ls_head_tab-tsf_type = ls_podata_created-po_header-doc_type.
              IF ls_head_tab-po_num IS NOT INITIAL.
                ls_head_tab-req_status = 'Success'.
              ELSE.
                ls_head_tab-req_status = 'Error'.
              ENDIF.
              IF lv_frm_plant IS INITIAL.
                ls_head_tab-error_msg = lv_frm_error.
              ENDIF.
              IF lv_to_plant IS INITIAL.
                ls_head_tab-error_msg = lv_to_error.
              ENDIF.
              MODIFY zotcounassheader FROM @ls_head_tab.
              IF sy-subrc NE 0.
                CLEAR ls_head_tab.
              ENDIF.
            ENDIF.


            LOOP AT lt_item INTO DATA(ls_item) USING KEY entity WHERE reqno = ls_podet-reqno AND itemmat = ls_podet-matnr.
              ls_item_tab-item_mat = ls_item-itemmat.
              ls_item_tab-po_num = ls_podata_created-po_header-po_number.
              IF ls_item_tab-po_num IS INITIAL.
*                ls_item_tab-itm_error = ls_podata_created-po_errors[ type = 'E'  ]-message.
                DATA(lv_std_err) = REDUCE string( INIT lv_err_msg = ``
                 FOR ls_err IN ls_podata_created-po_errors WHERE (  type = 'E' AND number <> '001' AND number <> '002' )
                 NEXT lv_err_msg = COND string(
                            WHEN lv_err_msg IS INITIAL
                            THEN ls_err-message
                            ELSE |{ lv_err_msg };{ ls_err-message }|
                          ) ).

                DATA(lv_cust_err) = REDUCE string( INIT lv_err_msg = ``
                FOR ls_err1 IN lt_error
                NEXT lv_err_msg = COND string(
                           WHEN lv_err_msg IS INITIAL
                           THEN ls_err1-message
                           ELSE |{ lv_err_msg };{ ls_error-message }|
                         ) ).

                ls_item_tab-itm_error = |{ lv_std_err }| & |{ lv_cust_err }|.
              ENDIF.
              ls_item_tab-tsf_qty = <lf_poitem>-quantity.
              ls_item_tab-req_qty = ls_item-reqqty.
              ls_item_tab-reqno = ls_item-reqno.
              IF  ls_item_tab-req_qty EQ ls_item_tab-tsf_qty AND ls_item_tab-po_num IS NOT INITIAL.
                ls_item_tab-itm_status = 'Success'.
              ELSE.
                ls_item_tab-itm_status = 'Error'.
              ENDIF.

              MODIFY zotcounassitem FROM @ls_item_tab.
              IF sy-subrc NE 0.
                CLEAR ls_item_tab.
              ENDIF.
            ENDLOOP.


          ENDIF.

        ENDLOOP.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_z_r_otc_ounasspurord DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_ounasspurord RESULT result.

ENDCLASS.

CLASS lhc_z_r_otc_ounasspurord IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
