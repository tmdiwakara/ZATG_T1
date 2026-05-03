CLASS lhc_z_r_ptp_pinnaclepurchorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_ptp_pinnaclepurchorder RESULT result.

    METHODS sendreportemail FOR MODIFY
      IMPORTING keys FOR ACTION z_r_ptp_pinnaclepurchorder~sendreportemail.
    METHODS createsto FOR MODIFY
      IMPORTING keys    FOR ACTION z_r_ptp_pinnaclepurchorder~createsto

      RESULT    results .

ENDCLASS.

CLASS lhc_z_r_ptp_pinnaclepurchorder IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD sendreportemail.

    DATA: lv_sender_email TYPE cl_bcs_mail_message=>ty_address VALUE 'testinvoices@altayer.com',
          lv_recipient_id TYPE cl_bcs_mail_message=>ty_address,
          lv_istest       TYPE abap_bool VALUE abap_false.

    READ ENTITIES OF z_r_ca_parameter
    ENTITY parametertable
    ALL FIELDS WITH VALUE #( ( %key = VALUE #( ricefid = 'PTP-E0016' propseq = '0001' actioncode = 'SENDEMAIL' ) ) )
    RESULT DATA(lt_result).

    DATA(ls_param) = VALUE #( lt_result[ 1 ] OPTIONAL ).

    LOOP AT lt_result INTO DATA(ls_param_temp) WHERE propname1 = 'sender'.
      lv_sender_email = ls_param_temp-propertyval1.
      lv_recipient_id = ls_param_temp-propertyval2.
      lv_istest = ls_param_temp-propertyval3.
    ENDLOOP.


    " Create range tables for purchase order and items
    DATA: lr_po_numbers TYPE RANGE OF ebeln,
          lr_po_items   TYPE RANGE OF ebelp.

    LOOP AT keys INTO DATA(ls_key).
      " Add purchase order to range
      APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_key-purchaseorder ) TO lr_po_numbers.

      " Add purchase order item to range if provided
      IF ls_key-purchaseorderitem IS NOT INITIAL.
        APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_key-purchaseorderitem ) TO lr_po_items.
      ENDIF.
    ENDLOOP.

    IF lines( lr_po_numbers ) > 0.
      " Fetch stock transfer data with proper mapping
      SELECT * FROM z_c_ptp_pinnaclestktransorder
      WHERE stocktransferorderno IN @lr_po_numbers
        AND ( stocktransferorderitemno IN @lr_po_items )
      INTO TABLE @DATA(lt_stock_transfer_data).

      IF sy-subrc <> 0.
        " No data found, optionally handle this case (e.g., log or exit)
        RETURN.
      ENDIF.

      " Convert to sorted table for FILTER operation
      DATA: lt_sorted_data TYPE SORTED TABLE OF z_c_ptp_pinnaclestktransorder
                           WITH NON-UNIQUE KEY receivingplant.

      lt_sorted_data = CORRESPONDING #( lt_stock_transfer_data ).

      IF lines( lt_sorted_data ) > 0.
        " Group data by receiving plant (studio location)
        DATA: lr_studio_groups TYPE SORTED TABLE OF werks_d WITH UNIQUE KEY table_line.

        LOOP AT lt_sorted_data INTO DATA(ls_data).
          IF ls_data-receivingplant IS NOT INITIAL.
            INSERT ls_data-receivingplant INTO TABLE lr_studio_groups.
          ENDIF.
        ENDLOOP.

        " Process each studio location group
        LOOP AT lr_studio_groups INTO DATA(lv_studio_location).

          IF lv_istest = abap_false.
            " Get email recipient for this studio location
            CLEAR lv_recipient_id.
            SELECT SINGLE FROM z_i_ptp_email_recipient
              FIELDS emailaddress
              WHERE ltrim( studiolocid,'0' ) = @lv_studio_location
              INTO @lv_recipient_id.

            IF sy-subrc <> 0.
              lv_recipient_id = 'testinvoices@altayer.com'.
            ENDIF.

          ENDIF.

          IF lv_recipient_id IS NOT INITIAL.

            " Filter data for current studio location
            DATA(lt_filtered_data) = FILTER #( lt_sorted_data WHERE receivingplant = lv_studio_location ).


            IF lines( lt_filtered_data ) > 0.
              TRY.
                  " Create CSV content with correct headers (aligned with CDS view metadata)
                  DATA(lv_csv_content) =
  |{ TEXT-001 },{ TEXT-002 },{ TEXT-003 },{ TEXT-004 }{ cl_abap_char_utilities=>cr_lf }|.
                  LOOP AT lt_filtered_data INTO ls_data.
                    " Escape fields that might contain commas
                    DATA(lv_material_desc) = |"{ ls_data-materialdescription }"|.
                    DATA(lv_product_img) = |"{ ls_data-productimgname }"|.
                    DATA(lv_material) = |"{ ls_data-material }"|.  " Prevent scientific notation

                    lv_csv_content = |{ lv_csv_content }{ ls_data-stocktransferorderno },{ ls_data-stocktransferorderitemno },|
                    && |{ lv_material },{ ls_data-supplyingplant },{ ls_data-receivingplant },{ ls_data-storagelocation },{ ls_data-potype },|
                    && |{ ls_data-brand },{ ls_data-purorg },{ ls_data-gender },{ ls_data-materialhierarchycategory },{ lv_material_desc },|
                    && |{ lv_product_img },{ ls_data-colour },{ ls_data-colorsize },{ ls_data-season },{ ls_data-class },{ ls_data-coo },|
                    && |{ ls_data-createdby },{ ls_data-createddate },{ ls_data-studioissuancedate },{ ls_data-studioreceiveddate }{ cl_abap_char_utilities=>cr_lf }|.
                  ENDLOOP.


                  " Generate filename with studio location
                  GET TIME STAMP FIELD DATA(lv_timestamp).
                  DATA(lv_timestamp_string) = |{ lv_timestamp }|.
                  DATA(lv_date_part) = lv_timestamp_string+0(8).
                  DATA(lv_time_part) = lv_timestamp_string+8(6).
                  DATA(lv_attachment_name) = |PINNACLESTO_{ lv_date_part }_{ lv_time_part }.CSV|.

                  " Add to email queue
                  INSERT VALUE #(
                    sender = lv_sender_email
                    recipient = lv_recipient_id
                    subject = |{  text-005 } { lv_studio_location } - { lv_attachment_name }|
                    csv_content = lv_csv_content
                    attachment_name = lv_attachment_name
                  ) INTO TABLE zcl_bp_r_ptp_pinnacle_po=>gt_email_queue.

                CATCH cx_root INTO DATA(lx_error).
                  " Log error but continue processing - no re-raise in behavior implementation
              ENDTRY.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD createsto.

    TYPES: BEGIN OF lty_temp_item,
             purchasegroup        TYPE ekgrp,
             supplierplant        TYPE werks_d,
             plant                TYPE werks_d,
             purchaseordertype    TYPE bsart,
             companycode          TYPE bukrs,
             purchaseorganization TYPE ekorg,
             currency             TYPE waers,
             suppliervendor       TYPE lifnr,
             variantmaterial      TYPE matnr,
             storagelocation      TYPE lgort_d,
             pounit               TYPE meins,
             quantity             TYPE menge_d,
           END OF lty_temp_item.

    TYPES: BEGIN OF lty_plant_combo,
             purchasegroup TYPE ekgrp,
             supplierplant TYPE werks_d,
             plant         TYPE werks_d,
           END OF lty_plant_combo.

    DATA ls_po_data TYPE zptpbulkpocreate_s.
    DATA lt_po_data TYPE zptpbulkpocreate_t.

    " Use standard table instead of sorted table for flexibility
    DATA: lt_temp_items TYPE TABLE OF lty_temp_item.

    " Collect all items from keys
    LOOP AT keys INTO DATA(ls_key).

      " Determine Purchase Order Type based on Company Code comparison
      DATA(lv_po_type) = ls_key-%param-purchaseordertype.

      " Get company codes for both plants from I_ValuationArea CDS view
      DATA lv_supp_bukrs TYPE bukrs.
      DATA lv_recv_bukrs TYPE bukrs.

      SELECT SINGLE companycode FROM i_valuationarea
        WHERE valuationarea = @ls_key-%param-supplierplant
        INTO @lv_supp_bukrs.                              "#EC CI_SUBRC

      SELECT SINGLE companycode FROM i_valuationarea
        WHERE valuationarea = @ls_key-%param-plant
        INTO @lv_recv_bukrs.                              "#EC CI_SUBRC

      " Determine document type based on company code comparison
      " ZUB = Same company code (Intra-company)
      " ZINT = Different company codes (Inter-company)
      IF lv_supp_bukrs IS NOT INITIAL AND lv_recv_bukrs IS NOT INITIAL.
        IF lv_supp_bukrs = lv_recv_bukrs.
          lv_po_type = 'ZUB'.
        ELSE.
          lv_po_type = 'ZINT'.
        ENDIF.
      ENDIF.

      APPEND VALUE #(
        purchasegroup = COND #( WHEN ls_key-%param-purchasegroup IS INITIAL
                                THEN 'Z09'
                                ELSE ls_key-%param-purchasegroup )
        supplierplant = ls_key-%param-supplierplant
        plant = ls_key-%param-plant
        purchaseordertype = lv_po_type
        companycode = ls_key-%param-companycode
        purchaseorganization = ls_key-%param-purchaseorganization
        currency = ls_key-%param-currency
        suppliervendor = ls_key-%param-suppliervendor
        variantmaterial = ls_key-%param-variantmaterial
        storagelocation = ls_key-%param-storagelocation
        pounit = ls_key-%param-pounit
        quantity = ls_key-%param-quantity
      ) TO lt_temp_items.
    ENDLOOP.

    " Get unique purchase groups
    DATA: lt_pg_groups TYPE SORTED TABLE OF ekgrp WITH UNIQUE KEY table_line.
    LOOP AT lt_temp_items INTO DATA(ls_temp_item).
      INSERT ls_temp_item-purchasegroup INTO TABLE lt_pg_groups.
    ENDLOOP.

    " Process each Purchase Group
    LOOP AT lt_pg_groups INTO DATA(lv_purchase_group).

      " Filter items for this purchase group using WHERE clause
      DATA lt_pg_items TYPE TABLE OF lty_temp_item.
      LOOP AT lt_temp_items INTO ls_temp_item WHERE purchasegroup = lv_purchase_group.
        APPEND ls_temp_item TO lt_pg_items.
      ENDLOOP.

      " Get unique plant combinations within this purchase group
      DATA: lt_plant_combos TYPE SORTED TABLE OF lty_plant_combo
                            WITH UNIQUE KEY purchasegroup supplierplant plant.

      LOOP AT lt_pg_items INTO ls_temp_item.
        INSERT VALUE #( purchasegroup = ls_temp_item-purchasegroup
                        supplierplant = ls_temp_item-supplierplant
                        plant = ls_temp_item-plant ) INTO TABLE lt_plant_combos.
      ENDLOOP.

      " Process each Plant combination within the purchase group
      LOOP AT lt_plant_combos INTO DATA(ls_plant_combo).

        " Filter items for this plant combination
        DATA lt_po_items TYPE TABLE OF lty_temp_item..
        LOOP AT lt_pg_items INTO ls_temp_item
          WHERE supplierplant = ls_plant_combo-supplierplant
            AND plant = ls_plant_combo-plant.
          APPEND ls_temp_item TO lt_po_items.
        ENDLOOP.

        IF lines( lt_po_items ) > 0.
          CLEAR ls_po_data.

          " Use first item for header data
          READ TABLE lt_po_items INDEX 1 INTO DATA(ls_first_item).

          " Set PO header data
          ls_po_data-po_header-doc_type = ls_first_item-purchaseordertype.
          ls_po_data-po_header-comp_code = ls_first_item-companycode.
          ls_po_data-po_header-purch_org = ls_first_item-purchaseorganization.
          ls_po_data-po_header-pur_group = ls_first_item-purchasegroup.
          ls_po_data-po_header-currency = ls_first_item-currency.
          ls_po_data-po_header-suppl_vend = ls_first_item-suppliervendor.
          ls_po_data-po_header-suppl_plnt = ls_first_item-supplierplant.

          " Set change indicators
          ls_po_data-po_headerx-doc_type = abap_true.
          ls_po_data-po_headerx-comp_code = abap_true.
          ls_po_data-po_headerx-purch_org = abap_true.
          ls_po_data-po_headerx-pur_group = abap_true.
          ls_po_data-po_headerx-currency = abap_true.
          ls_po_data-po_headerx-suppl_vend = abap_true.
          ls_po_data-po_headerx-suppl_plnt = abap_true.

          " Add all items for this group as PO items
          DATA(lv_item_counter) = 0.
          LOOP AT lt_po_items INTO DATA(ls_item).
            lv_item_counter = lv_item_counter + 10.

            " Determine Item Category based on Document Type
            " ZUB -> Item Category = 'U'
            " ZINT -> Item Category = blank (space)
            DATA(lv_item_cat) = COND pstyp( WHEN ls_first_item-purchaseordertype = 'ZUB'
                                            THEN 'U'
                                            ELSE '' ).

            APPEND VALUE #(
              po_item = |{ lv_item_counter WIDTH = 5 ALIGN = RIGHT PAD = '0' }|
              material = ls_item-variantmaterial
              plant = ls_item-plant
              stge_loc = ls_item-storagelocation
              po_unit = ls_item-pounit
              quantity = ls_item-quantity
              item_cat = lv_item_cat
            ) TO ls_po_data-po_item.

            " Set item change indicators
            APPEND VALUE #(
              po_item = |{ lv_item_counter WIDTH = 5 ALIGN = RIGHT PAD = '0' }|
              material = abap_true
              plant = abap_true
              stge_loc = abap_true
              po_unit = abap_true
              quantity = abap_true
              item_cat = COND #( WHEN lv_item_cat IS NOT INITIAL THEN abap_true ELSE abap_false )
            ) TO ls_po_data-po_itemx.
          ENDLOOP.

          APPEND ls_po_data TO lt_po_data.
          DATA(lo_po_handler) = zcl_ptp_po_create_handler=>get_epo_handler( ).
          lo_po_handler->set_po_data( lt_po_data ).
          lo_po_handler->create_pos( ).

          DATA(lt_success) = lo_po_handler->get_createdpodata( ).
          DATA(lt_failed) = lo_po_handler->get_failedpodata( ).

          " Handle failure
          LOOP AT lt_success INTO DATA(ls_fail) WHERE po_order IS INITIAL.
            LOOP AT ls_fail-po_item INTO DATA(ls_po_item).
              LOOP AT ls_fail-po_errors INTO DATA(ls_po_error).
                results = VALUE #( BASE results ( %cid = keys[ 1 ]-%cid %param-iserror = abap_true
                                                           %param-errormessage = ls_po_error-message
                                                           %param-material = ls_po_item-material
                                                           %param-plant = ls_po_item-plant   )
                                    ).
              ENDLOOP.
            ENDLOOP.
          ENDLOOP.

          " Handle success
          LOOP AT lt_success INTO DATA(ls_success) WHERE po_order IS NOT INITIAL.
            LOOP AT ls_success-po_item INTO ls_po_item.
              results = VALUE #( BASE results ( %cid = keys[ 1 ]-%cid %param-iserror = abap_false
                                                         %param-material = ls_po_item-material
                                                         %param-plant = ls_po_item-plant
                                                         %param-purchaseorder = ls_success-po_order
                                                         %param-purchaseorderitem = ls_po_item-po_item )
                                  ).
            ENDLOOP.
          ENDLOOP.

          CLEAR lt_po_data.

        ENDIF.

        CLEAR: lt_po_items.
      ENDLOOP.
      CLEAR: lt_plant_combos,lt_pg_items.
    ENDLOOP.

*    " Create POs if data exists
*    IF lines( lt_po_data ) > 0.
*      DATA(lo_po_handler) = zcl_ptp_po_create_handler=>get_epo_handler( ).
*      lo_po_handler->set_po_data( lt_po_data ).
*      lo_po_handler->create_pos( ).
*
*      DATA(lt_success) = lo_po_handler->get_createdpodata( ).
*      DATA(lt_failed) = lo_po_handler->get_failedpodata( ).
*
*      " Handle success and failure as needed
*      IF lt_success IS NOT INITIAL.
*        LOOP AT lt_success INTO DATA(ls_success).
*          " Log or process successful POs
*          IF ls_success-po_item IS NOT INITIAL.
*            " Successful PO creation logic here
*            LOOP AT ls_success-po_item INTO DATA(ls_po_item).
*              results = VALUE #( ( %cid = keys[ 1 ]-%cid %param-iserror = abap_true %param-errormessage = |STO failed-1| %param-material = ls_po_item-material %param-plant = ls_po_item-plant   )
*                                 ( %cid = keys[ 1 ]-%cid %param-iserror = abap_true %param-errormessage = |STO failed-2| %param-material = ls_po_item-material %param-plant = '4000'   )
*                                 ( %cid = keys[ 1 ]-%cid %param-iserror = abap_false %param-purchaseorder = ls_success-po_order  %param-purchaseorderitem = ls_po_item-po_item  %param-material = ls_po_item-material %param-plant = '404'    )
*                                 ( %cid = keys[ 1 ]-%cid %param-iserror = abap_false %param-purchaseorder = ls_success-po_order  %param-purchaseorderitem = ls_po_item-po_item %param-material = ls_po_item-material %param-plant = '408'    ) ).
*
*            ENDLOOP.
*            " Example: Log the created PO number
*          ELSE.
*            " Handle PO creation errors here
*          ENDIF.
*
*        ENDLOOP.
*      ENDIF.
*
*    ENDIF.

  ENDMETHOD.



ENDCLASS.

CLASS lcl_z_r_ptp_pinnaclepurchorder DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_ptp_pinnaclepurchorder IMPLEMENTATION.

  METHOD save_modified.
    " Process email queue
    LOOP AT zcl_bp_r_ptp_pinnacle_po=>gt_email_queue INTO DATA(ls_email).
      TRY.
          DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).

          lo_mail->set_sender( ls_email-sender ).
          lo_mail->add_recipient( ls_email-recipient ).
          lo_mail->set_subject( ls_email-subject ).
          lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
              iv_content = '<h1>Stock Transfer Order Report</h1><p>Please find the attached CSV report containing stock transfer order information.</p>'
              iv_content_type = 'text/html' ) ).

          " Add CSV attachment
          lo_mail->add_attachment( cl_bcs_mail_textpart=>create_instance(
              iv_content      = ls_email-csv_content
              iv_content_type = 'text/csv'
              iv_filename     = ls_email-attachment_name ) ).

          lo_mail->send_async( ).

        CATCH cx_root INTO DATA(lx_error).
          " Log error but continue processing
      ENDTRY.
    ENDLOOP.

    CLEAR: zcl_bp_r_ptp_pinnacle_po=>gt_email_queue.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
