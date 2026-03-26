CLASS lhc_luxotticapo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR luxotticapurchaseorder RESULT result.
    METHODS createpurchorder FOR MODIFY
      IMPORTING keys FOR ACTION luxotticapurchaseorder~createpurchorder RESULT result.

ENDCLASS.

CLASS lhc_luxotticapo IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD createpurchorder.
    TYPES:BEGIN OF lty_pogrp_mapping,
            ean_no   TYPE matnr,
            material TYPE matnr,
            po_group TYPE matnr,
          END OF lty_pogrp_mapping.

    DATA lt_podata TYPE zptpbulkpocreate_t.
    DATA ls_podata TYPE zptpbulkpocreate_s.
    DATA lt_podata_created TYPE zptpbulkpocreate_t.
    DATA ls_podata_created TYPE zptpbulkpocreate_s.
    DATA ls_poheaderdata TYPE zptppoheader_s.
    DATA ls_poheaderdata_x TYPE zptppoheader_x_s.
    DATA ls_poitemdata TYPE zptppoitem_s.
    DATA ls_poitemdata_x TYPE zptppoitem_x_s.
    DATA lt_inputdata TYPE TABLE OF z_a_ptp_luxotticapoline WITH EMPTY KEY.
    DATA ls_inputdata TYPE z_a_ptp_luxotticapoline.
    DATA ls_errorline TYPE z_a_ptp_luxotticafileout.
    DATA lt_errorlist TYPE TABLE OF z_a_ptp_luxotticafileout.
    DATA ls_errorline_new TYPE z_a_ptp_luxotticafileout.
    DATA lt_errorlist_new TYPE TABLE OF z_a_ptp_luxotticafileout.
    DATA ls_errormessage TYPE z_a_ptp_luxotticafileout-message.

    DATA ls_poheaderdata_created TYPE zptppoheader_s.
    DATA ls_poitemdata_created TYPE zptppoitem_s.
    DATA ls_po_errors_created TYPE zptpbulkpocreate_s-po_errors.
    DATA ls_bapiret2 TYPE bapiret2.
    DATA lt_bapiret2 TYPE TABLE OF bapiret2.
    DATA lt_parameter TYPE TABLE OF z_i_ca_parameter.
    DATA ls_parameter TYPE z_i_ca_parameter.

    DATA lv_po_item TYPE ebelp.
    DATA lv_po_item_counter TYPE i.
    DATA lv_po_error_row TYPE bapi_line.

    DATA : lv_para_werks TYPE werks_d,
           lv_para_purch_org TYPE ekorg,
           lv_para_doc_type TYPE esart,
           lv_para_vendor TYPE elifn,
           lv_error_file TYPE abap_boolean.

    DATA(lv_invaliddata) = abap_false.
    DATA(lo_pohandler) = zcl_ptp_po_create_handler=>get_epo_handler( ).

    lt_inputdata = CORRESPONDING #( keys[ 1 ]-%param-polines ).

    " Read configuration parameters
    SELECT ricefid, actioncode, propseq, propname1, propertyval1, propertydesc1,
           propname2, propertyval2, propertydesc2, propname3, propertyval3, propertydesc3,
           propname4, propertyval4, propertydesc4, propname5, propertyval5, propertydesc5,
           propertydata, paracomment, owner, createdby, createdat, lastchangedby, lastchangedat
      FROM z_i_ca_parameter
      WHERE ricefid = 'PTP_IB_I0009'
      ORDER BY PRIMARY KEY
      INTO TABLE @lt_parameter.
    IF sy-subrc = 0.

      READ TABLE lt_parameter INTO ls_parameter WITH KEY ricefid = 'PTP_IB_I0009'
                                                         actioncode = 'CREATE_PO'
                                                         propseq = '1'
                                                         propname1 = 'WERKS'.
      IF sy-subrc = 0.
        lv_para_werks = ls_parameter-propertyval1.
      ENDIF.

      READ TABLE lt_parameter INTO ls_parameter WITH KEY ricefid = 'PTP_IB_I0009'
                                                         actioncode = 'CREATE_PO'
                                                         propseq = '2'
                                                         propname1 = 'PURCH_ORG'.
      IF sy-subrc = 0.
        lv_para_purch_org = ls_parameter-propertyval1.
      ENDIF.

      READ TABLE lt_parameter INTO ls_parameter WITH KEY ricefid = 'PTP_IB_I0009'
                                                         actioncode = 'CREATE_PO'
                                                         propseq = '3'
                                                         propname1 = 'DOC_TYPE'.
      IF sy-subrc = 0.
        lv_para_doc_type = ls_parameter-propertyval1.
      ENDIF.

      READ TABLE lt_parameter INTO ls_parameter WITH KEY ricefid = 'PTP_IB_I0009'
                                                         actioncode = 'CREATE_PO'
                                                         propseq = '4'
                                                         propname1 = 'VENDOR'.
      IF sy-subrc = 0.
        lv_para_vendor = ls_parameter-propertyval1.
      ENDIF.

    ENDIF.

    " Join input data with additional purchase group data
    SELECT inputdata~documentnumber, inputdata~trantype, inputdata~customercode,
           inputdata~customername, inputdata~documentdate, inputdata~quantity,
           inputdata~locationtype, inputdata~storecode, inputdata~skustatuscode,
           inputdata~upcean, inputdata~luxoticcasku, inputdata~uom,
           inputdata~skudescription, inputdata~sapitem, inputdata~filename,
           additnldata~product, additnldata~purchasinggroup,
           additnldata~companycode, additnldata~ean11
    FROM @lt_inputdata AS inputdata
    LEFT OUTER JOIN z_i_ptp_luxotticapurchasegroup AS additnldata ON additnldata~ean11 = CAST( inputdata~upcean AS CHAR )
    INTO TABLE @DATA(lt_podataall).
    IF sy-subrc = 0.

      " Get EAN to material mapping
      SELECT product, alternativeunit, consecutivenumber, productstandardid
      FROM i_productunitofmeasureean
      FOR ALL ENTRIES IN @lt_podataall
      WHERE productstandardid = @lt_podataall-ean11
      ORDER BY PRIMARY KEY
      INTO TABLE @DATA(lt_mean).
      IF sy-subrc = 0.

        " Get purchasing group from plant data
        SELECT matnr, werks, ekgrp
        FROM z_i_ptp_marc_ext
        FOR ALL ENTRIES IN @lt_mean
        WHERE matnr = @lt_mean-product
        AND   werks = '105'
        ORDER BY PRIMARY KEY
        INTO TABLE @DATA(lt_marc). "#EC CI_SUBRC


      ENDIF.

    ENDIF.

    " Enrich PO data with purchasing group from MARC
    LOOP AT lt_podataall INTO DATA(ls_podataall).

      DATA(ls_mean) = VALUE #( lt_mean[ productstandardid = ls_podataall-ean11 ] OPTIONAL ).
      IF ls_mean IS NOT INITIAL.
      ENDIF.
      READ TABLE lt_mean INTO ls_mean WITH KEY productstandardid = ls_podataall-ean11.
      IF sy-subrc = 0.

        READ TABLE lt_marc INTO DATA(ls_marc) WITH KEY matnr = ls_mean-product
                                                       werks = lv_para_werks.
        IF sy-subrc = 0.
          ls_podataall-purchasinggroup = ls_marc-ekgrp.
          MODIFY lt_podataall FROM ls_podataall.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " Validate mandatory fields
    LOOP AT lt_podataall INTO FINAL(ls_checkinvalidline).
      CLEAR : ls_errorline.
      ls_errorline = CORRESPONDING #( ls_checkinvalidline ).

      IF ls_checkinvalidline-companycode IS INITIAL.
        lv_invaliddata = abap_true.
        ls_errormessage = 'Company Code Couldn''t be derived'(005).
        ls_errorline-type = 'E'.
        CONCATENATE ls_errorline-message ls_errormessage INTO ls_errorline-message SEPARATED BY '|'.
        CLEAR : ls_errormessage.
      ENDIF.
      IF ls_checkinvalidline-purchasinggroup IS INITIAL.
        lv_invaliddata = abap_true.
        ls_errormessage = 'Purchasing Group Couldn''t be derived'(006).
        ls_errorline-type = 'E'.
        CONCATENATE ls_errorline-message ls_errormessage INTO ls_errorline-message SEPARATED BY '|'.
        CLEAR : ls_errormessage.
      ENDIF.
      IF ls_checkinvalidline-product IS INITIAL.
        lv_invaliddata = abap_true.
        ls_errormessage = 'Invalid UPC/EAN.Material Couldn''t be derived'(007).
        ls_errorline-type = 'E'.
        CONCATENATE ls_errorline-message ls_errormessage INTO ls_errorline-message SEPARATED BY '|'.
        CLEAR : ls_errormessage.
      ENDIF.

      ls_errorline-saploctype = ls_podataall-locationtype.
      ls_errorline-processind = 'E'.
      APPEND ls_errorline TO lt_errorlist.

    ENDLOOP.

    IF lv_invaliddata EQ abap_false.
      CLEAR lt_errorlist.
    ENDIF.

    CLEAR : lv_po_item_counter.

    " Group PO data by purchasing group and document number
    CLEAR : lv_po_item_counter.
    LOOP AT lt_podataall ASSIGNING FIELD-SYMBOL(<lf_luxoticcapoline>)
     GROUP BY ( purchasinggroup = <lf_luxoticcapoline>-purchasinggroup documentnumber = <lf_luxoticcapoline>-documentnumber )
     INTO DATA(lt_podatagroup).
      CLEAR : lv_po_item_counter,
              ls_podata-po_item,
              ls_podata-po_itemx.

      " Build PO item data for each line in group
      LOOP AT GROUP lt_podatagroup ASSIGNING FIELD-SYMBOL(<lf_poline_in_group>).
        CLEAR : ls_poitemdata, ls_poitemdata_x.
        lv_po_item_counter = lv_po_item_counter + 10.
        <lf_poline_in_group>-sapitem = lv_po_item_counter.

        ls_poitemdata = CORRESPONDING #( <lf_poline_in_group> ).

        ls_poitemdata = VALUE #( BASE ls_poitemdata
           po_item       = lv_po_item_counter
           material      = <lf_poline_in_group>-product
           plant         = lv_para_werks
           quantity      = <lf_poline_in_group>-quantity
         ).

        APPEND ls_poitemdata TO ls_podata-po_item.

        ls_poitemdata_x-po_item = lv_po_item_counter.
        ls_poitemdata_x-po_itemx = abap_true.
        ls_poitemdata_x-material = abap_true.
        ls_poitemdata_x-plant = abap_true.
        ls_poitemdata_x-quantity = abap_true.

        APPEND ls_poitemdata_x TO ls_podata-po_itemx.

        " Build PO header data from first item in group
        IF sy-tabix = 1.
          CLEAR : ls_podata-po_header,
                  ls_podata-po_headerx,
                  ls_poheaderdata,
                  ls_poheaderdata_x.

          ls_poheaderdata = CORRESPONDING #( <lf_poline_in_group> ).

          ls_poheaderdata-comp_code = <lf_poline_in_group>-companycode.
          ls_poheaderdata-purch_org = lv_para_purch_org.
          ls_poheaderdata-pur_group = <lf_poline_in_group>-purchasinggroup.
          ls_poheaderdata-doc_type = lv_para_doc_type.
          ls_poheaderdata-vendor = lv_para_vendor.
          ls_poheaderdata-our_ref = <lf_poline_in_group>-documentnumber.
          ls_poheaderdata-doc_date = <lf_poline_in_group>-documentdate.

          ls_podata-po_header = ls_poheaderdata.

          ls_poheaderdata_x-comp_code = abap_true.
          ls_poheaderdata_x-purch_org = abap_true.
          ls_poheaderdata_x-pur_group = abap_true.
          ls_poheaderdata_x-doc_type = abap_true.
          ls_poheaderdata_x-vendor = abap_true.
          ls_poheaderdata_x-our_ref = abap_true.
          ls_poheaderdata_x-doc_date = abap_true.
          ls_podata-po_headerx = ls_poheaderdata_x.

        ENDIF.

      ENDLOOP.
      IF ls_podata IS NOT INITIAL.
        APPEND ls_podata TO lt_podata.
      ELSE.
        lv_invaliddata = abap_false.
      ENDIF.

    ENDLOOP.

    " Create POs if data is valid
    IF lv_invaliddata = abap_false.
      lo_pohandler->set_po_data( io_po_orders = lt_podata ).
      lo_pohandler->create_pos( ).
      lo_pohandler->get_createdpodata( RECEIVING ro_po_orders = lt_podata_created ).
    ENDIF.

    " Process created PO results and build error list
    IF lt_podata_created IS NOT INITIAL.
      CLEAR : ls_errorline, lv_error_file.
      LOOP AT lt_podata_created INTO ls_podata_created.
        LOOP AT ls_podata_created-po_item ASSIGNING FIELD-SYMBOL(<lf_poitem>).
          CLEAR : ls_podataall, ls_errorline.
          READ TABLE lt_podataall INTO ls_podataall WITH KEY documentnumber = ls_podata_created-po_header-our_ref
                                                             purchasinggroup = ls_podata_created-po_header-pur_group
                                                             sapitem = <lf_poitem>-po_item.
          IF sy-subrc = 0.

            MOVE-CORRESPONDING ls_podataall TO ls_errorline.

            ls_errorline-sappo = ls_podata_created-po_header-po_number.
            ls_errorline-sapitem = <lf_poitem>-po_item.
            CLEAR : lv_po_error_row.
            lv_po_error_row = <lf_poitem>-po_item.
            lv_po_error_row = lv_po_error_row / 10.
            ls_errorline-sapsupplier = ls_podata_created-po_header-vendor.
            ls_errorline-saploc = <lf_poitem>-plant.
            ls_errorline-saploctype = ls_podataall-locationtype.
            ls_errorline-filename = ls_podataall-filename.

            CLEAR : lt_bapiret2, ls_bapiret2.
            lt_bapiret2 = ls_podata_created-po_errors.

            " Check for item-level errors
            READ TABLE lt_bapiret2 INTO ls_bapiret2 WITH KEY type = 'E'
                                                             parameter = 'POITEM'
                                                             row = lv_po_error_row.
            IF sy-subrc = 0.
              lv_error_file = 'X'.
              ls_errorline-type = ls_bapiret2-type.
              ls_errorline-processind = ls_bapiret2-type.
              ls_errorline-id = ls_bapiret2-id.
              ls_errorline-msgno = ls_bapiret2-number.
              CONCATENATE ls_errorline-message
                          ls_bapiret2-message
                          INTO ls_errorline-message SEPARATED BY '|'.
            ELSE.
              ls_errorline-type = 'S'.
              ls_errorline-processind = 'S'.
              ls_errorline-id = ls_bapiret2-id.
              ls_errorline-msgno = ls_bapiret2-number.
              CLEAR : ls_errorline-message.
            ENDIF.

            APPEND ls_errorline TO lt_errorlist.

          ENDIF.

        ENDLOOP.
      ENDLOOP.
    ENDIF.

    " Retain the input data row order in output
    CLEAR : lt_errorlist_new[], ls_errorline_new, ls_errorline.

    LOOP AT lt_inputdata INTO ls_inputdata.

      READ TABLE lt_errorlist INTO ls_errorline WITH KEY upcean = ls_inputdata-upcean.
      IF sy-subrc = 0.
        IF lv_error_file = 'X'.
          CLEAR : ls_errorline-sappo.
          IF ls_errorline-type = 'S'.
            CLEAR : ls_errorline-type.
          ENDIF.
          IF ls_errorline-processind = 'S'.
            CLEAR : ls_errorline-processind.
          ENDIF.
        ENDIF.
        APPEND ls_errorline TO lt_errorlist_new.
      ENDIF.

    ENDLOOP.

    result = VALUE #( FOR ls_errorlist_new IN lt_errorlist_new
               ( %cid = keys[ 1 ]-%cid
                 %param = ls_errorlist_new ) ).


  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_ptp_luxotticapo DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_ptp_luxotticapo IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
