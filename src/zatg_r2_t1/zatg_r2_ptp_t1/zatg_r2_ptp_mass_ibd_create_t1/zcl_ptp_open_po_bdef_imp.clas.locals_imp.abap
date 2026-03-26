CLASS lcl_lhc_open_po DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR open_po RESULT result.

    METHODS containeridcheck FOR VALIDATE ON SAVE
      IMPORTING keys FOR open_po~containeridcheck.

    METHODS datavalidate FOR VALIDATE ON SAVE
      IMPORTING keys FOR open_po~datavalidate.
    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION open_po~loadexcelcontent RESULT result.


*    METHODS get_instance_features FOR INSTANCE FEATURES
*      IMPORTING keys REQUEST requested_features FOR open_po RESULT result.

ENDCLASS.

CLASS lcl_lhc_open_po IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD containeridcheck.

    READ ENTITIES OF z_r_ptp_open_po IN LOCAL MODE
    ENTITY open_po
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result).

    DATA(lt_data) = lt_result[].
    IF lt_data IS NOT INITIAL.

      SORT lt_data BY containerid.
      DELETE ADJACENT DUPLICATES FROM lt_data COMPARING containerid.
      DELETE lt_data WHERE containerid IS INITIAL.

      IF lt_data IS NOT INITIAL.
        SELECT FROM i_deliverydocument AS likp INNER JOIN @lt_data AS container_data
        ON likp~deliverydocumentbysupplier = container_data~containerid
        FIELDS deliverydocumentbysupplier
        INTO TABLE @DATA(lt_containerid).
        IF lt_containerid IS NOT INITIAL OR sy-subrc IS NOT INITIAL.
          LOOP AT lt_containerid ASSIGNING FIELD-SYMBOL(<lf_containerid>).
            reported-open_po = VALUE #( BASE reported-open_po FOR ls_row IN lt_data (
                                       %key = ls_row-%key
                                       %msg = new_message_with_text(
                                                severity = if_abap_behv_message=>severity-warning
                                                text     = |Container ID - { <lf_containerid>-deliverydocumentbysupplier }, already Exist |
                                              )

                                       ) ).
          ENDLOOP.
        ENDIF.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD datavalidate.

  ENDMETHOD.


  METHOD loadexcelcontent.
    TYPES: BEGIN OF lty_response,
             status      TYPE c LENGTH 1,
             purchaseord TYPE ebeln,
             orditm      TYPE ebelp,
             material    TYPE matnr,
             message     TYPE string,
             filename    TYPE string,
             createdby   TYPE syst-uname,
             createdon   TYPE timestamp,
           END OF lty_response,
           ltt_response TYPE STANDARD TABLE OF  lty_response WITH EMPTY KEY.

    TYPES: ltt_raw_data TYPE STANDARD TABLE OF z_c_ptp_open_po WITH DEFAULT KEY.
    DATA: lt_data        TYPE STANDARD TABLE OF z_c_ptp_open_po,
          lo_struct_desc TYPE REF TO cl_abap_structdescr,
          ls_response    TYPE lty_response,
          lt_response    TYPE STANDARD TABLE OF z_a_ptp_response,
          lt_comp        TYPE cl_abap_structdescr=>component_table,
          lt_field_map   TYPE TABLE OF string,
          lv_excel_col   TYPE string,
          lv_col_index   TYPE i.


    zcl_ptp_excel_data_extract=>readexceldata(
      EXPORTING
        iv_ricef_id   = keys[ 1 ]-%param-ricef_id
        iv_file_id    = keys[ 1 ]-%param-file_id
*        iv_filename   =
        iv_table_type = 'Z_C_PTP_OPEN_PO'
      IMPORTING
        er_excel_data = DATA(lr_data)
        es_excel_info = DATA(ls_excel_info)
    ).

    FIELD-SYMBOLS: <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lr_data->* TO <lf_t_temp_data>.

    lt_data = CORRESPONDING #( <lf_t_temp_data> ).

    DELETE lt_data WHERE packingqty IS INITIAL.

    IF lt_data IS NOT INITIAL.

      DATA(lt_raw_data) = CORRESPONDING ltt_raw_data( lt_data ).

      " PO number check
      DATA(lt_po_num) = lt_raw_data[].
      SORT lt_po_num BY purchaseorder orditm.
*      DELETE ADJACENT DUPLICATES FROM lt_po_num COMPARING purchaseorder orditm.

      SELECT FROM i_purchaseorderitemapi01 AS ekpo RIGHT OUTER JOIN @lt_po_num AS data
      ON ekpo~purchaseorder = data~purchaseorder
      AND ekpo~purchaseorderitem = data~orditm
      FIELDS ekpo~purchaseorder AS purchaseorder, ekpo~purchaseorderitem AS orderitem, data~purchaseorder AS excelpo, data~orditm AS excelitem,
             data~material AS excelmaterial, data~dummy AS dummy
      INTO TABLE @DATA(lt_valid_po).

      IF lt_valid_po IS NOT INITIAL AND sy-subrc IS INITIAL.
        failed-open_po = VALUE #( BASE failed-open_po FOR ls_po IN lt_valid_po WHERE ( purchaseorder IS INITIAL )
                                     (  %key-dummy = ls_po-dummy ) ) .
        reported-open_po = VALUE #( BASE reported-open_po FOR ls_po IN lt_valid_po WHERE ( purchaseorder IS INITIAL )
                             (  %msg  = new_message(
                                  id  = 'ZATG_PTP'
                              number  = '008'
                                  v1  = |>{ ls_po-excelpo }|
                                  v2  = |>{ ls_po-excelitem }|
                                  v3  = |>{ ls_po-excelmaterial }|
                             severity = if_abap_behv_message=>severity-error )
                              ) ).
        CLEAR: lt_po_num, lt_valid_po.

        "Supplier validation
        DATA(lt_temp_data) = lt_raw_data[].
        SORT lt_temp_data BY supplier.
*        DELETE ADJACENT DUPLICATES FROM lt_temp_data COMPARING supplier.

        IF lt_temp_data IS NOT INITIAL.
          SELECT FROM i_supplier AS lfa1 RIGHT OUTER JOIN @lt_temp_data AS data
          ON lfa1~supplier = data~supplier
          FIELDS lfa1~supplier AS supplier, data~supplier AS excelsupplier, data~purchaseorder AS excelpo, data~orditm AS excelitem,
             data~material AS excelmaterial, data~dummy AS dummy
          INTO TABLE @DATA(lt_valid_supplier).

          IF lt_valid_supplier IS NOT INITIAL AND sy-subrc IS INITIAL.
            failed-open_po = VALUE #( BASE failed-open_po FOR ls_row IN lt_valid_supplier WHERE ( supplier IS INITIAL )
                                      (  %key-dummy = ls_row-dummy ) ) .
            reported-open_po = VALUE #( BASE reported-open_po FOR ls_row IN lt_valid_supplier WHERE ( supplier IS INITIAL )
                                 (  %msg  = new_message(
                                      id  = 'ZATG_PTP'
                                  number  = '009'
                                      v1  = |{ ls_row-excelsupplier }|
                                      v2  = |>{ ls_row-excelpo }|
                                      v3  = |>{ ls_row-excelitem }|
                                      v4  = |>{ ls_row-excelmaterial }|
                                 severity = if_abap_behv_message=>severity-error )
                                  ) ).
          ENDIF.
        ENDIF.
        CLEAR: lt_temp_data, lt_valid_supplier.

        "Plant validation
        lt_temp_data = lt_raw_data[].
        SORT lt_temp_data BY plant.
*        DELETE ADJACENT DUPLICATES FROM lt_temp_data COMPARING plant.

        IF lt_temp_data IS NOT INITIAL.
          SELECT FROM i_plant AS t001w RIGHT OUTER JOIN @lt_temp_data AS data
          ON t001w~plant = data~plant
          FIELDS t001w~plant AS plant, data~plant AS excelplant, data~purchaseorder AS excelpo, data~orditm AS excelitem,
             data~material AS excelmaterial, data~dummy AS dummy
          INTO TABLE @DATA(lt_valid_plant).

          IF lt_valid_plant IS NOT INITIAL AND sy-subrc IS INITIAL.
            failed-open_po = VALUE #( BASE failed-open_po FOR ls_plant IN lt_valid_plant WHERE ( plant IS INITIAL )
                                     (  %key-dummy = ls_plant-dummy ) ) .
            reported-open_po = VALUE #( BASE reported-open_po FOR ls_plant IN lt_valid_plant WHERE ( plant IS INITIAL )
                                 (  %msg  = new_message(
                                      id  = 'ZATG_PTP'
                                  number  = '010'
                                      v1  = |{ ls_plant-excelplant }|
                                      v2  = |>{ ls_plant-excelpo }|
                                      v3  = |>{ ls_plant-excelitem }|
                                      v4  = |>{ ls_plant-excelmaterial }|
                                 severity = if_abap_behv_message=>severity-error )
                                  ) ).
          ENDIF.
        ENDIF.
        CLEAR: lt_temp_data, lt_valid_plant.

        "Sloc validation
        lt_temp_data = lt_raw_data[].
        SORT lt_temp_data BY sloc.
*        DELETE ADJACENT DUPLICATES FROM lt_temp_data COMPARING sloc.

        IF lt_temp_data IS NOT INITIAL.
          SELECT FROM i_storagelocation AS sloc RIGHT OUTER JOIN @lt_temp_data AS data
          ON sloc~storagelocation = data~sloc
          FIELDS sloc~storagelocation AS strloc, data~sloc AS excelsloc, data~purchaseorder AS excelpo, data~orditm AS excelitem,
             data~material AS excelmaterial, data~dummy AS dummy
          INTO TABLE @DATA(lt_valid_sloc).

          IF lt_valid_sloc IS NOT INITIAL AND sy-subrc IS INITIAL.
            DELETE ADJACENT DUPLICATES FROM lt_valid_sloc COMPARING strloc excelsloc.

            failed-open_po = VALUE #( BASE failed-open_po FOR ls_sloc IN lt_valid_sloc WHERE ( strloc IS INITIAL )
                                     (  %key-dummy = ls_sloc-dummy ) ) .
            reported-open_po = VALUE #( BASE reported-open_po FOR ls_sloc IN lt_valid_sloc WHERE ( strloc IS INITIAL )
                                 (  %msg  = new_message(
                                      id  = 'ZATG_PTP'
                                  number  = '011'
                                      v1  = |{ ls_sloc-excelsloc }|
                                      v2  = |>{ ls_sloc-excelpo }|
                                      v3  = |>{ ls_sloc-excelitem }|
                                      v4  = |>{ ls_sloc-excelmaterial }|
                                 severity = if_abap_behv_message=>severity-error )
                                  ) ).
          ENDIF.
        ENDIF.
        CLEAR: lt_temp_data, lt_valid_sloc.


      ENDIF.

      "Post validation if no failure is reported then proceed for IDOC creation
      IF failed-open_po IS INITIAL.
        DATA(lo_create_ibd) = NEW zcl_ptp_ibd_creation_via_idoc( ).

        lo_create_ibd->call_wrapper_idoc_ibd_create(
          EXPORTING
            it_data        = lt_raw_data
          IMPORTING
            et_idoc_status = DATA(lt_status)
            et_idoc_data   = DATA(lt_idoc_data)
        ).

        SORT lt_status BY status.
        DATA(lt_temp) = lt_status.

        LOOP AT lt_status ASSIGNING FIELD-SYMBOL(<lf_status>) WHERE status EQ '51' OR status EQ '60'.
          CASE <lf_status>-status.
            WHEN '51' OR '60'.
              DATA(ls_data) = CONV zif_ptp_wrap_idoc_input_synch=>ty_e1edl24( VALUE #( lt_idoc_data[ segnum = <lf_status>-segnum segnam = 'E1EDL24' ]-sdata OPTIONAL ) ).
              IF ls_data IS NOT INITIAL.
                CONDENSE: <lf_status>-stapa1, <lf_status>-stapa2, <lf_status>-stapa3, <lf_status>-stapa4.
                FIND ALL OCCURRENCES OF '&' IN <lf_status>-statxt MATCH COUNT DATA(lv_count).
                CASE lv_count.

                  WHEN 1.
                    IF ls_data-vgbel = <lf_status>-stapa1.
                      CLEAR <lf_status>-stapa1.
                    ENDIF.
                    <lf_status>-stapa1 = |{ <lf_status>-stapa1 }>{ ls_data-vgbel }>{ ls_data-vgpos }>{ ls_data-matnr ALPHA = OUT } |.

                  WHEN 2.
                    IF ls_data-vgbel = <lf_status>-stapa2.
                      CLEAR <lf_status>-stapa2.
                    ELSEIF ls_data-vgpos = <lf_status>-stapa2.
                      CLEAR <lf_status>-stapa2.
                    ENDIF.
                    IF ls_data-vgbel = <lf_status>-stapa1.
                      CLEAR <lf_status>-stapa1.
                    ENDIF.
                    <lf_status>-stapa2 = |{ <lf_status>-stapa2 }>{ ls_data-vgbel }>{ ls_data-vgpos }>{ ls_data-matnr ALPHA = OUT } |.

                  WHEN 3.
                    IF ls_data-vgbel = <lf_status>-stapa3.
                      CLEAR <lf_status>-stapa3.
                    ELSEIF ls_data-vgpos = <lf_status>-stapa3.
                      CLEAR <lf_status>-stapa3.
                    ENDIF.
                    IF ls_data-vgbel = <lf_status>-stapa2.
                      CLEAR <lf_status>-stapa2.
                    ENDIF.

                    <lf_status>-stapa3 = |{ <lf_status>-stapa3 }>{ ls_data-vgbel }>{ ls_data-vgpos }>{ ls_data-matnr ALPHA = OUT } |.

                  WHEN 4.

                    IF ls_data-vgbel = <lf_status>-stapa4.
                      CLEAR <lf_status>-stapa4.
                    ELSEIF ls_data-vgpos = <lf_status>-stapa4.
                      CLEAR <lf_status>-stapa4.
                    ENDIF.
                    IF ls_data-vgbel = <lf_status>-stapa3.
                      CLEAR <lf_status>-stapa3.
                    ENDIF.
                    <lf_status>-stapa4 = |{ <lf_status>-stapa4 }>{ ls_data-vgbel }>{ ls_data-vgpos }>{ ls_data-matnr ALPHA = OUT } |.
                ENDCASE.
              ENDIF.
          ENDCASE.
          CLEAR ls_data.
        ENDLOOP.

        " Check if status 51 exists
        DATA(lv_has_success) = COND abap_bool(
          WHEN ( line_exists( lt_status[ status = '51' ] ) )
          THEN abap_false
          WHEN ( line_exists( lt_status[ status = '60' ] ) )
          THEN abap_false
          ELSE abap_true ).

        " If no success status, collect all error messages with status 51
        IF lv_has_success = abap_false.

*      " Filter status 51 entries and concatenate messages
          " Update reported structure
          reported-open_po =  VALUE #( BASE reported-open_po  FOR ls_status IN lt_status WHERE ( status = '51' OR status = '60' )
                                     (
                                       %msg = new_message(
                         id       = ls_status-stamid
                         number   = ls_status-stamno
                         severity = if_abap_behv_message=>severity-error
                         v1       = ls_status-stapa1
                         v2       = ls_status-stapa2
                         v3       = ls_status-stapa3
                         v4       = ls_status-stapa4
                     ) ) ).

          lt_response = VALUE ltt_response( FOR ls_message1 IN reported-open_po
                     LET lo_message1 = CAST if_t100_dyn_msg( ls_message1-%msg )
                         lv_text = lo_message1->if_message~get_text( )
                     IN ( VALUE #(
                                   status  = 'E'
                                   message = segment( val = lv_text index = 1 sep = '>' )
                               purchaseord = segment( val = lv_text index = 2 sep = '>' )
                                    orditm = segment( val = lv_text index = 3 sep = '>' )
                                  material = segment( val = lv_text index = 4 sep = '>' )
                              filename = ls_excel_info-filename
                              createdby = ls_excel_info-createdby
                              createdon = ls_excel_info-createdat
                              ) )
                         ).

        ELSE.

          " Update reported structure
          IF ( line_exists( lt_status[ status = '53' ] ) OR line_exists( lt_status[ status = '52' ] ) ) .
            reported-open_po =  VALUE #( BASE reported-open_po FOR ls_status IN lt_status WHERE ( status = '53' OR status = '52' )
              (
*               %key = lt_data[ 1 ]-%key  " Assuming single entity context
                %msg = new_message(
                         id       = ls_status-stamid
                         number   = ls_status-stamno
                         severity = if_abap_behv_message=>severity-success
                         v1       = ls_status-stapa1
                         v2       = ls_status-stapa2
                         v3       = ls_status-stapa3
                         v4       = ls_status-stapa4
                       ) ) ).

            lt_response = VALUE ltt_response( FOR ls_message1 IN reported-open_po
                     LET lo_message1 = CAST if_t100_dyn_msg( ls_message1-%msg )
                         lv_text = lo_message1->if_message~get_text( )
                     IN ( VALUE #(
                                   status  = 'S'
                                   message = segment( val = lv_text index = 1 sep = '>' )
                                   filename = ls_excel_info-filename
                                   createdby = ls_excel_info-createdby
                                   createdon = ls_excel_info-createdat
                              ) )
                         ).


          ENDIF.
        ENDIF.
      ENDIF.

    ELSE.
      reported-open_po =  VALUE #( (  %msg = new_message_with_text(
                                      severity = if_abap_behv_message=>severity-error
                                      text     = 'No Packing QTY found for processing'
                                  ) ) ) .

      lt_response = VALUE ltt_response( FOR ls_message1 IN reported-open_po
                      LET lo_message1 = CAST if_t100_dyn_msg( ls_message1-%msg )
                          lv_text = lo_message1->if_message~get_text( )
                      IN ( VALUE #(
                                    status  = 'E'
                                    message = segment( val = lv_text index = 1 sep = '>' )
*                                  purchaseord = segment( val = lv_text index = 2 sep = '>' )
*                                       orditm = segment( val = lv_text index = 3 sep = '>' )
*                                     material = segment( val = lv_text index = 4 sep = '>' )
                               filename = ls_excel_info-filename
                               createdby = ls_excel_info-createdby
                               createdon = ls_excel_info-createdat
                               ) )
                          ).
    ENDIF.

    result = VALUE #(  BASE result FOR ls_resp IN lt_response ( %cid = sy-tabix
                                                                %param = ls_resp ) ).

    SORT lt_response BY purchaseorder orditm.
    zcl_ptp_singlton_mail_rspnse=>send_mail_response( it_mail_data = CORRESPONDING #( lt_response ) ).

    "Delete the entry from the staging table based on the RICEF ID
    DELETE FROM zca_file_upload WHERE ricef_id  = @ls_excel_info-ricefid
                                  AND file_name = @ls_excel_info-filename
                                  AND file_id   = @ls_excel_info-fileid. "#EC CI_SUBRC
    IF sy-subrc IS INITIAL.
      CLEAR ls_excel_info.
    ENDIF.
  ENDMETHOD.



ENDCLASS.

CLASS lcl_lsc_ptp_open_po_saver DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_lsc_ptp_open_po_saver IMPLEMENTATION.

  METHOD save_modified.

    DATA: ls_response TYPE z_a_ptp_response,
          lt_response TYPE STANDARD TABLE OF z_a_ptp_response.

    zcl_ptp_singlton_mail_rspnse=>get_instance( )->get_mail_response(
      IMPORTING
        et_mail_data = lt_response
    ).

    DATA(lo_create_ibd) = NEW zcl_ptp_ibd_creation_via_idoc( ).

**   send the mail as attachment
    lo_create_ibd->send_mail_with_attachment(
      it_idoc_status = CORRESPONDING #( lt_response )
      iv_receiver    = sy-uname
    ).
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
