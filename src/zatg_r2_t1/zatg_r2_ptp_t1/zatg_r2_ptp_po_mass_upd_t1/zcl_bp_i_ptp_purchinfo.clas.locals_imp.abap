CLASS lsc_z_i_ptp_purchinfo DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_purchinfo IMPLEMENTATION.

  METHOD save.
  ENDMETHOD.

ENDCLASS.

"-----------------------------------------------------------------------
"                        Behavior Change Tracking
"------------------------------------------------------------------------
" Include Name : ZCL_BP_I_PTP_PURCHINFO.clas.locals_imp.abap
" Description  : Local handler classes for PIR behavior actions (RAP EML)
"------------------------------------------------------------------------
" Created/Changed by              | ----Date------| Change#/Transport
" A.A. Vidura                     |  20251019     | DS4K905788
"------------------------------------------------------------------------
" Notes : RAP-based update using I_PurchasingInfoRecordTP entity
"------------------------------------------------------------------------

CLASS lhc_purchaseinforecord DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    METHODS download_template FOR MODIFY
      IMPORTING keys   FOR ACTION purchaseinforecord~downloadpurchinfotemplate
      RESULT    result.

    METHODS process_excel FOR MODIFY
      IMPORTING keys   FOR ACTION purchaseinforecord~processpurchinfoexcel
      RESULT    result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR purchaseinforecord RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ purchaseinforecord RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK purchaseinforecord.

ENDCLASS.

CLASS lhc_purchaseinforecord IMPLEMENTATION.

  METHOD download_template.
    DATA: lt_excel_data   TYPE TABLE OF z_a_ptp_purchinfo_excel,
          ls_result       TYPE z_a_ptp_purchinfo_dnld_rslt,
          lt_headers      TYPE zcl_ca_excel_generator=>tt_column_headers,
          ls_excel_result TYPE zcl_ca_excel_generator=>ty_excel_result,
          lv_where        TYPE string,
          lt_where        TYPE TABLE OF string,
          lv_timestamp    TYPE string,
          lv_filename     TYPE string.

    lv_filename = |PURCHINFO_Upload_Template.xlsx|.

    " Build dynamic WHERE clause based on parameters
    READ TABLE keys INTO DATA(key) INDEX 1.
    IF sy-subrc = 0.
      CLEAR lt_where.

      IF key-%param-variant_material IS NOT INITIAL.
        APPEND |material = '{ key-%param-variant_material }'| TO lt_where.
      ENDIF.

      IF key-%param-supplier IS NOT INITIAL.
        APPEND |supplier = '{ key-%param-supplier }'| TO lt_where.
      ENDIF.

      IF key-%param-purchasing_organization IS NOT INITIAL.
        APPEND |purchasingorganization = '{ key-%param-purchasing_organization }'| TO lt_where.
      ENDIF.

      IF key-%param-purchasing_group IS NOT INITIAL.
        APPEND |purchasinggroup = '{ key-%param-purchasing_group }'| TO lt_where.
      ENDIF.

      " Query data if filters provided - COMMENTED OUT FOR EMPTY TEMPLATE
*      IF lt_where IS NOT INITIAL.
*        CONCATENATE LINES OF lt_where INTO lv_where SEPARATED BY ' AND '.
*
*        SELECT material AS variant_material,
*               supplier AS supplier,
*               purchasinginforecord AS info_record,
*               purchasinginforecordcategory AS purchasing_info_record_cat,
*               netpriceamount AS net_price_amount,
*               netpricequantity AS net_price_quantity,
*               purchasingorganization AS purchasing_organization,
*               purchasinggroup AS purchasing_group
*          FROM z_i_ptp_purchinfo
*          WHERE (lv_where)
*          INTO CORRESPONDING FIELDS OF TABLE @lt_excel_data.
*      ENDIF.
    ENDIF.

    " Generate Excel even if no data (blank template)
    TRY.
        " Updated column headers to new template order (12 columns)
        lt_headers = VALUE #(
          ( column = 1  header = 'Info Record' )
          ( column = 2  header = 'Info Record Category' )
          ( column = 3  header = 'Variant Material' )
          ( column = 4  header = 'Supplier' )
          ( column = 5  header = 'Purchasing Organization' )
          ( column = 6  header = 'Purchasing Group' )
          ( column = 7  header = 'Plant' )
          ( column = 8  header = 'ATI VPN' )
          ( column = 9  header = 'Supplier VPN' )
          ( column = 10 header = 'Net Price Amount' )
          ( column = 11 header = 'Price Unit' )
          ( column = 12 header = 'Order Unit' )
        ).

        " Create Excel using custom generator
        ls_excel_result = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_excel_data
          it_headers    = lt_headers
          iv_sheet_name = 'Purchase Info Upload'
        ).

        " Prepare result - map using %param with %cid (Field names match abstract entity)
        APPEND VALUE #(
          %cid = key-%cid
          %param = VALUE #(
            filename    = ls_excel_result-filename
            filecontent = ls_excel_result-filecontent
            mimetype    = ls_excel_result-mimetype
            filesize    = ls_excel_result-filesize
          ) ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        " Error handling
        APPEND VALUE #(
          %cid = key-%cid
          %param = VALUE #(
            filename = |Error: { lx_error->get_text( ) }|
          ) ) TO result.
    ENDTRY.

  ENDMETHOD.

  METHOD process_excel.
    " Process Excel file upload for PIR price updates using RAP
    DATA: lt_excel_data           TYPE TABLE OF z_a_ptp_purchinfo_excel,
          lt_result               TYPE TABLE OF z_a_ptp_purchinfo_result,
          ls_result               TYPE z_a_ptp_purchinfo_result,
          lv_pir                  TYPE infnr,
          lv_plant                TYPE werks_d,
          lv_file_id              TYPE sysuuid_x16,
          lv_is_test_run          TYPE abap_boolean,
          lt_errors               TYPE TABLE OF string,
          lt_error_fields         TYPE TABLE OF string,
          lv_message_text         TYPE string,
          lv_field_name           TYPE string,
          lv_consolidated_message TYPE string,
          lv_consolidated_fields  TYPE string,
          lv_error_index          TYPE i.

    FIELD-SYMBOLS: <lt_excel_source> TYPE STANDARD TABLE.

    DATA(lo_inforecord_inst) = zcl_ptp_purchase_info_record=>get_instance( ).

    " Get Excel data from file upload (parameters: file_id, is_test_run)
    READ TABLE keys INDEX 1 INTO DATA(ls_action_key).
    IF sy-subrc <> 0.
      APPEND VALUE #(
        %cid = ls_action_key-%cid
        %param = VALUE #(
          row_number    = 0
          status        = 'E'
          message_type  = 'E'
          message       = 'No action parameters provided'
        ) ) TO result.
      RETURN.
    ENDIF.

    lv_file_id     = ls_action_key-%param-file_id.
    lv_is_test_run = ls_action_key-%param-is_test_run.

    IF lv_file_id IS INITIAL.
      APPEND VALUE #(
        %cid = ls_action_key-%cid
        %param = VALUE #(
          row_number    = 0
          status        = 'E'
          message_type  = 'E'
          message       = 'File ID is missing'
          field_name    = 'FILE_ID'
        ) ) TO result.
      RETURN.
    ENDIF.

    TRY.
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = zcl_atg_ptp_constants=>gc_ptp_e0002
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_PURCHINFO_EXCEL'
          IMPORTING
            er_excel_data = DATA(lr_excel_data)
            es_excel_info = DATA(ls_excel_meta) ).

        ASSIGN lr_excel_data->* TO <lt_excel_source>.
        IF <lt_excel_source> IS ASSIGNED.
          lt_excel_data = CORRESPONDING #( <lt_excel_source> ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_excel_error).
        APPEND VALUE #(
          %cid = ls_action_key-%cid
          %param = VALUE #(
            row_number    = 0
            status        = 'E'
            message_type  = 'E'
            message       = |Excel retrieval failed: { lx_excel_error->get_text( ) }|
            field_name    = 'FILE_ID'
          ) ) TO result.
        RETURN.
    ENDTRY.

    "**********************************************************************
    " PARSE FORMATTED VALUES (Price Amount, Price Unit, Order Unit)
    "**********************************************************************
    " Excel may contain formatted values like "10.00 THB" in net_price_amount
    " or "1 EA" in net_price_quantity/order_unit columns. Extract numeric values.
    DATA: lv_value_str  TYPE string,
          lv_amount_str TYPE string,
          lv_code_str   TYPE string.

    LOOP AT lt_excel_data ASSIGNING FIELD-SYMBOL(<fs_excel>).
      " Parse Net Price Amount: "10.00 THB" -> extract "10.00"
      IF <fs_excel>-net_price_amount IS NOT INITIAL.
        lv_value_str = CONV string( <fs_excel>-net_price_amount ).
        CONDENSE lv_value_str.
        IF lv_value_str CS ' '.
          SPLIT lv_value_str AT space INTO lv_amount_str lv_code_str.
          IF lv_amount_str IS NOT INITIAL.
            TRY.
                <fs_excel>-net_price_amount = CONV #( lv_amount_str ).
              CATCH cx_root.
                " Keep original if conversion fails
            ENDTRY.
          ENDIF.
        ENDIF.
      ENDIF.

      " Parse Price Unit (net_price_quantity): "1 EA" -> extract "1"
      IF <fs_excel>-net_price_quantity IS NOT INITIAL.
        lv_value_str = CONV string( <fs_excel>-net_price_quantity ).
        CONDENSE lv_value_str.
        IF lv_value_str CS ' '.
          SPLIT lv_value_str AT space INTO lv_amount_str lv_code_str.
          IF lv_amount_str IS NOT INITIAL.
            TRY.
                <fs_excel>-net_price_quantity = CONV #( lv_amount_str ).
              CATCH cx_root.
                " Keep original if conversion fails
            ENDTRY.
          ENDIF.
        ENDIF.
      ENDIF.

      " Parse Order Unit: "1 EA" -> extract "EA"
      IF <fs_excel>-order_unit IS NOT INITIAL.
        lv_value_str = CONV string( <fs_excel>-order_unit ).
        CONDENSE lv_value_str.
        IF lv_value_str CS ' '.
          SPLIT lv_value_str AT space INTO lv_amount_str lv_code_str.
          IF lv_code_str IS NOT INITIAL.
            <fs_excel>-order_unit = lv_code_str.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDLOOP.

    "**********************************************************************
    " FILTER OUT EMPTY ROWS (All key fields are INITIAL)
    "**********************************************************************
    " Remove rows where all critical fields are empty
    DELETE lt_excel_data WHERE info_record IS INITIAL
                           AND variant_material IS INITIAL
                           AND supplier IS INITIAL
                           AND purchasing_organization IS INITIAL
                           AND purchasing_group IS INITIAL
                           AND net_price_amount IS INITIAL.

    " Re-check if data is empty after filtering
    IF lt_excel_data IS INITIAL.
      APPEND VALUE #(
        %cid = ls_action_key-%cid
        %param = VALUE #(
          row_number    = 0
          status        = 'W'
          message_type  = 'W'
          message       = 'Excel file contains only empty rows'
          field_name    = 'FILE_CONTENT'
        ) ) TO result.
      RETURN.
    ENDIF.

    " Declare RAP response structures
    DATA: lt_failed   TYPE RESPONSE FOR FAILED i_purchasinginforecordtp,
          lt_reported TYPE RESPONSE FOR REPORTED i_purchasinginforecordtp.

    " Declare validation tracking table
    DATA: BEGIN OF ls_validated_row,
            row_number     TYPE int4,
            excel_data     TYPE z_a_ptp_purchinfo_excel,
            pir_number     TYPE infnr,
            plant          TYPE werks_d,
            supplier_int   TYPE lifnr,
            material_int   TYPE matnr,
            purch_org      TYPE ekorg,
            purch_grp      TYPE ekgrp,
            info_category  TYPE esokz,
            cond_record_no TYPE knumh,
            validity_end   TYPE datbi,
            has_errors     TYPE abap_boolean,
            error_message  TYPE string,
            error_fields   TYPE string,
          END OF ls_validated_row,
          lt_validated_rows LIKE TABLE OF ls_validated_row.

    DATA: lv_validation_errors TYPE abap_boolean VALUE abap_false.

    "**********************************************************************
    " PHASE 1: VALIDATE ALL ROWS (Collect all errors before processing)
    "**********************************************************************
    LOOP AT lt_excel_data INTO DATA(ls_excel).
      CLEAR: ls_validated_row, lt_errors, lt_error_fields.
      ls_validated_row-row_number = sy-tabix.
      ls_validated_row-excel_data = ls_excel.
      ls_validated_row-has_errors = abap_false.

      " Validate required fields - collect all errors
      IF ls_excel-supplier IS INITIAL.
        APPEND 'Supplier is required' TO lt_errors.
        APPEND 'SUPPLIER' TO lt_error_fields.
      ENDIF.

      " Material validation (variant_material is the material field from FSD template)
      IF ls_excel-variant_material IS INITIAL.
        APPEND 'Variant Material is required' TO lt_errors.
        APPEND 'VARIANT_MATERIAL' TO lt_error_fields.
      ENDIF.

      DATA(lv_supplier_int) = CONV lifnr( |{ ls_excel-supplier ALPHA = IN }| ).
      DATA(lv_material_int) = CONV matnr( |{ ls_excel-variant_material ALPHA = IN WIDTH = 18 }| ).
      DATA(lv_purch_org) = CONV ekorg( |{ ls_excel-purchasing_organization  ALPHA = IN }| ).
      DATA(lv_purch_grp) = CONV ekgrp( |{ ls_excel-purchasing_group ALPHA = IN }| ).

      ls_validated_row-supplier_int = lv_supplier_int.
      ls_validated_row-material_int = lv_material_int.
      ls_validated_row-purch_org = lv_purch_org.
      ls_validated_row-purch_grp = lv_purch_grp.

      IF ls_excel-purchasing_organization IS INITIAL.
        APPEND 'Purchasing Organization is required' TO lt_errors.
        APPEND 'PURCHASING_ORGANIZATION' TO lt_error_fields.
      ENDIF.

      IF ls_excel-purchasing_group IS INITIAL.
        APPEND 'Purchasing Group is required' TO lt_errors.
        APPEND 'PURCHASING_GROUP' TO lt_error_fields.
      ENDIF.

      IF ls_excel-net_price_amount <= 0.
        APPEND 'Net price must be greater than 0' TO lt_errors.
        APPEND 'NET_PRICE_AMOUNT' TO lt_error_fields.
      ENDIF.

      " Price Unit validation - FSD Line 702: EINE-PEINH is mandatory
      IF ls_excel-net_price_quantity IS INITIAL.
        APPEND 'Price Unit is required' TO lt_errors.
        APPEND 'NET_PRICE_QUANTITY' TO lt_error_fields.
      ELSEIF ls_excel-net_price_quantity <= 0.
        APPEND 'Price Unit must be greater than 0' TO lt_errors.
        APPEND 'NET_PRICE_QUANTITY' TO lt_error_fields.
      ENDIF.

      " Always validate master data (even if basic fields have errors)
      " Only skip if the key fields are completely missing
      IF ls_excel-supplier IS NOT INITIAL.
        " Validate Supplier against master data
        SELECT SINGLE supplier
          FROM i_supplier_vh
          WHERE supplier = @lv_supplier_int
          INTO @DATA(lv_check_supplier).

        IF sy-subrc <> 0.
          APPEND |Invalid Supplier: { ls_result-supplier }| TO lt_errors.
          APPEND 'SUPPLIER' TO lt_error_fields.
        ENDIF.
      ENDIF.

      IF ls_excel-variant_material IS NOT INITIAL.
        " Validate Material against master data
        SELECT SINGLE product
          FROM i_product
          WHERE product = @lv_material_int
          INTO @DATA(lv_check_material).

        IF sy-subrc <> 0.
          APPEND |Invalid Material: { ls_result-material }| TO lt_errors.
          APPEND 'MATERIAL' TO lt_error_fields.
        ENDIF.
      ENDIF.

      IF ls_excel-purchasing_organization IS NOT INITIAL.
        " Validate Purchasing Organization
        SELECT SINGLE purchasingorganization
          FROM i_purchasingorganization
          WHERE purchasingorganization = @lv_purch_org
          INTO @DATA(lv_check_porg).

        IF sy-subrc <> 0.
          APPEND |Invalid Purchasing Organization: { ls_excel-purchasing_organization }| TO lt_errors.
          APPEND 'PURCHASING_ORGANIZATION' TO lt_error_fields.
        ENDIF.
      ENDIF.

      IF ls_excel-purchasing_group IS NOT INITIAL.
        " Validate Purchasing Group
        SELECT SINGLE purchasinggroup
          FROM i_purchasinggroup
          WHERE purchasinggroup = @lv_purch_grp
          INTO @DATA(lv_check_pgrp).

        IF sy-subrc <> 0.
          APPEND |Invalid Purchasing Group: { ls_excel-purchasing_group }| TO lt_errors.
          APPEND 'PURCHASING_GROUP' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " Find PIR number - use provided info_record if available, otherwise derive
      IF lt_errors IS INITIAL.
        IF ls_excel-info_record IS NOT INITIAL.
          " Info Record provided - validate it exists
          DATA(lv_pir_input) = CONV infnr( |{ ls_excel-info_record ALPHA = IN }| ).
          SELECT SINGLE purchasinginforecord
            FROM z_i_ptp_purchinfo
            WHERE purchasinginforecord = @lv_pir_input
            INTO @lv_pir.
          IF sy-subrc <> 0.
            APPEND |Provided Info Record { ls_excel-info_record } not found| TO lt_errors.
            APPEND 'INFO_RECORD' TO lt_error_fields.
          ENDIF.
        ELSE.
          " Derive PIR from supplier + material + org + group
          SELECT SINGLE purchasinginforecord
            FROM z_i_ptp_purchinfo
            WHERE supplier = @lv_supplier_int
              AND material = @lv_material_int
              AND purchasingorganization = @lv_purch_org
              AND purchasinggroup = @lv_purch_grp
            INTO @lv_pir.
          IF sy-subrc <> 0.
            APPEND |No PIR found for Supplier { lv_supplier_int } Material { lv_material_int } Purch Org { lv_purch_org } Purch Group { lv_purch_grp }| TO lt_errors.
            APPEND 'SUPPLIER' TO lt_error_fields.
          ENDIF.
        ENDIF.

        IF lt_errors IS INITIAL.
          ls_validated_row-pir_number = lv_pir.

          " Get plant - use provided plant if available, otherwise lookup from PIR
          IF ls_excel-plant IS NOT INITIAL.
            lv_plant = ls_excel-plant.
            " Validate provided plant belongs to this PIR org/plant data
            SELECT SINGLE plant
              FROM i_purginforecdorgplntdataapi01
              WHERE purchasinginforecord = @lv_pir
                AND plant = @lv_plant
                AND purchasingorganization = @ls_excel-purchasing_organization
              INTO @DATA(lv_check_plant).
            IF sy-subrc <> 0 OR lv_check_plant IS INITIAL.
              APPEND |Plant { ls_excel-plant } not valid for PIR { lv_pir }| TO lt_errors.
              APPEND 'PLANT' TO lt_error_fields.
            ENDIF.
          ELSE.
            " Lookup plant from PIR org/plant data
            SELECT SINGLE plant
              FROM i_purginforecdorgplntdataapi01
              WHERE purchasinginforecord = @lv_pir
                AND purchasingorganization = @ls_excel-purchasing_organization
              INTO @lv_plant.
            IF sy-subrc <> 0.
              APPEND |No plant determined for PIR { lv_pir }| TO lt_errors.
              APPEND 'PLANT' TO lt_error_fields.
            ENDIF.
          ENDIF.

          " Get condition record details for later processing
          IF lt_errors IS INITIAL.
            SELECT SINGLE conditionrecord, conditionvalidityenddate, purchasinginforecordcategory
              FROM i_purginforecdcndnrecordtp
              WHERE purchasinginforecord = @lv_pir
                AND purchasingorganization = @ls_excel-purchasing_organization
                AND plant = @lv_plant
              INTO (@ls_validated_row-cond_record_no, @ls_validated_row-validity_end, @ls_validated_row-info_category).
          ENDIF.
        ENDIF.
      ENDIF.

      " Store validation result
      IF lt_errors IS NOT INITIAL.
        ls_validated_row-has_errors = abap_true.
        lv_validation_errors = abap_true.

        " Consolidate all validation errors for this row
        CLEAR: lv_consolidated_message, lv_consolidated_fields.

        LOOP AT lt_errors INTO lv_message_text.
          lv_error_index = sy-tabix.
          READ TABLE lt_error_fields INDEX lv_error_index INTO lv_field_name.

          IF lv_consolidated_message IS INITIAL.
            lv_consolidated_message = lv_message_text.
            lv_consolidated_fields = lv_field_name.
          ELSE.
            lv_consolidated_message = |{ lv_consolidated_message }; { lv_message_text }|.
            lv_consolidated_fields = |{ lv_consolidated_fields }, { lv_field_name }|.
          ENDIF.
        ENDLOOP.

        ls_validated_row-error_message = lv_consolidated_message.
        ls_validated_row-error_fields = lv_consolidated_fields.
      ELSE.
        " Store plant for successful validation
        ls_validated_row-plant = lv_plant.
      ENDIF.

      " Add to validated rows table
      APPEND ls_validated_row TO lt_validated_rows.

    ENDLOOP.

    "**********************************************************************
    " PHASE 2: RETURN ALL ERRORS IF ANY VALIDATION FAILED (All or Nothing)
    "**********************************************************************
    IF lv_validation_errors = abap_true.
      " At least one row has errors - return ALL rows with their status
      LOOP AT lt_validated_rows INTO ls_validated_row.
        CLEAR ls_result.
        ls_result-row_number = ls_validated_row-row_number.
        ls_result-supplier = |{ ls_validated_row-supplier_int ALPHA = OUT }|.
        ls_result-material = |{ ls_validated_row-material_int ALPHA = OUT }|.
        ls_result-purchasing_info_record = ls_validated_row-pir_number.

        IF ls_validated_row-has_errors = abap_true.
          ls_result-status = 'E'.
          ls_result-message_type = 'E'.
          ls_result-message = ls_validated_row-error_message.
          ls_result-field_name = ls_validated_row-error_fields.
        ELSE.
          " Valid row but blocked by other errors
          ls_result-status = 'I'.
          ls_result-message_type = 'I'.
          ls_result-message = 'Validation passed but blocked by errors in other rows'.
          ls_result-field_name = ''.
        ENDIF.

        APPEND ls_result TO lt_result.
      ENDLOOP.

      " Return all results and stop processing
      result = VALUE #( FOR ls IN lt_result
                        ( %cid = ls_action_key-%cid
                          %param = ls ) ).
      RETURN.
    ENDIF.

    "**********************************************************************
    " PHASE 3: PROCESS UPDATES (All rows validated successfully)
    "**********************************************************************
    " Process each validated row for update
    LOOP AT lt_validated_rows INTO ls_validated_row.
      CLEAR ls_result.
      ls_result-row_number = ls_validated_row-row_number.
      ls_result-supplier = |{ ls_validated_row-supplier_int ALPHA = OUT }|.
      ls_result-material = |{ ls_validated_row-material_int ALPHA = OUT }|.
      ls_result-purchasing_info_record = ls_validated_row-pir_number.

      DATA(ls_excel_current) = ls_validated_row-excel_data.
      DATA(lv_pir_current) = ls_validated_row-pir_number.
      DATA(lv_plant_current) = ls_validated_row-plant.

      " Process if no validation errors
      IF ls_validated_row-has_errors = abap_false.
        " Perform RAP update for PIR - Update Net Price and Price Unit
        IF lv_is_test_run = abap_true.
          ls_result-status = 'S'.
          ls_result-message_type = 'S'.
          ls_result-message = |Validation successful (test run) for PIR { lv_pir_current }|.
        ELSE.
          TRY.
              CLEAR: lt_failed, lt_reported.

              " Begin of change by Raghuram on 14/11/2025.
              DATA(lt_return) = lo_inforecord_inst->update_purchase_info_record(
                EXPORTING
                  ls_excel_data = ls_excel_current
                  iv_pir        = lv_pir_current
                   ).
              " End of change by Raghuram on 14/11/2025.

              " Combined update: Both PurgInfoRecdOrgPlantData and PurgInfoRecdCndnRecord in single EML
              IF sy-subrc = 0 AND ls_validated_row-cond_record_no IS NOT INITIAL.
                " Update both org/plant data AND condition record
                MODIFY ENTITIES OF i_purchasinginforecordtp
                  ENTITY purginforecdorgplantdata
                  UPDATE FIELDS (
                    netpriceamount
                    materialpriceunitqty
                  )
                  WITH VALUE #( (
                    %key-purchasinginforecord = lv_pir_current
                    %key-purchasingorganization = ls_excel_current-purchasing_organization
                    %key-plant = lv_plant_current
                    %key-purchasinginforecordcategory = ls_validated_row-info_category
                    netpriceamount = ls_excel_current-net_price_amount
                    materialpriceunitqty = ls_excel_current-net_price_quantity
                  ) )
                  ENTITY purginforecdcndnrecord
                  UPDATE FIELDS (
                    conditionratevalue
                    conditionquantity
                  )
                  WITH VALUE #( (
                    %key-purchasinginforecord = lv_pir_current
                    %key-purchasinginforecordcategory = ls_validated_row-info_category
                    %key-purchasingorganization = ls_excel_current-purchasing_organization
                    %key-plant = lv_plant_current
                    %key-conditionrecord = ls_validated_row-cond_record_no
                    %key-conditionvalidityenddate = ls_validated_row-validity_end
                    conditionratevalue = ls_excel_current-net_price_amount
                    conditionquantity = ls_excel_current-net_price_quantity
                  ) )
                  FAILED lt_failed
                  REPORTED lt_reported.

                " Check results from both entities
                IF lt_failed-purginforecdorgplantdata IS NOT INITIAL.
                  ls_result-status = 'E'.
                  ls_result-message_type = 'E'.
                  IF lt_reported-purginforecdorgplantdata IS NOT INITIAL.
                    READ TABLE lt_reported-purginforecdorgplantdata INDEX 1 ASSIGNING FIELD-SYMBOL(<reported>).
                    IF sy-subrc = 0 AND <reported>-%msg IS BOUND.
                      ls_result-message = <reported>-%msg->if_message~get_text( ).
                    ELSE.
                      ls_result-message = |Org/Plant data update failed for PIR { lv_pir_current }|.
                    ENDIF.
                  ELSE.
                    ls_result-message = |Org/Plant data update failed for PIR { lv_pir_current }|.
                  ENDIF.
                ELSEIF lt_failed-purginforecdcndnrecord IS NOT INITIAL.
                  ls_result-status = 'W'.
                  ls_result-message_type = 'W'.
                  IF lt_reported-purginforecdcndnrecord IS NOT INITIAL.
                    READ TABLE lt_reported-purginforecdcndnrecord INDEX 1 ASSIGNING FIELD-SYMBOL(<reported_cond>).
                    IF sy-subrc = 0 AND <reported_cond>-%msg IS BOUND.
                      ls_result-message = |PIR { lv_pir_current } org data updated, condition record warning: { <reported_cond>-%msg->if_message~get_text( ) }|.
                    ELSE.
                      ls_result-message = |PIR { lv_pir_current } org data updated, but condition record update failed|.
                    ENDIF.
                  ELSE.
                    ls_result-message = |PIR { lv_pir_current } org data updated, but condition record update failed|.
                  ENDIF.
                ELSE.
                  ls_result-status = 'S'.
                  ls_result-message_type = 'S'.
                  ls_result-message = |PIR { lv_pir_current } updated successfully (org data + condition record)|.
                ENDIF.
              ELSE.
                " Update only org/plant data (no condition record found)
                MODIFY ENTITIES OF i_purchasinginforecordtp
                  ENTITY purginforecdorgplantdata
                  UPDATE FIELDS (
                    netpriceamount
                    materialpriceunitqty
                  )
                  WITH VALUE #( (
                    %key-purchasinginforecord = lv_pir_current
                    %key-purchasinginforecordcategory = ls_validated_row-info_category
                    %key-purchasingorganization = ls_excel_current-purchasing_organization
                    %key-plant = lv_plant_current
                    netpriceamount = ls_excel_current-net_price_amount
                    materialpriceunitqty = ls_excel_current-net_price_quantity
                  ) )
                  FAILED lt_failed
                  REPORTED lt_reported.

                IF lt_failed IS NOT INITIAL.
                  ls_result-status = 'E'.
                  ls_result-message_type = 'E'.
                  IF lt_reported-purginforecdorgplantdata IS NOT INITIAL.
                    READ TABLE lt_reported-purginforecdorgplantdata INDEX 1 ASSIGNING <reported>.
                    IF sy-subrc = 0 AND <reported>-%msg IS BOUND.
                      ls_result-message = <reported>-%msg->if_message~get_text( ).
                    ELSE.
                      ls_result-message = |RAP update failed for PIR { lv_pir_current }|.
                    ENDIF.
                  ELSE.
                    ls_result-message = |RAP update failed for PIR { lv_pir_current }|.
                  ENDIF.
                ELSE.
                  ls_result-status = 'S'.
                  ls_result-message_type = 'S'.
                  ls_result-message = |PIR { lv_pir_current } org data updated (no condition record found)|.
                ENDIF.
              ENDIF.

            CATCH cx_root INTO DATA(lx_error).
              ls_result-status = 'E'.
              ls_result-message_type = 'E'.
              ls_result-message = |Error: { lx_error->get_text( ) }|.
          ENDTRY.
        ENDIF.  " Close IF lv_is_test_run
      ENDIF.

      IF ls_result-message_type IS INITIAL.
        ls_result-message_type = ls_result-status.
      ENDIF.

      APPEND ls_result TO lt_result.
    ENDLOOP.

    " Return results using %param with input %cid for tracking
    IF lt_result IS INITIAL.
      APPEND VALUE #(
        %cid = ls_action_key-%cid
        %param = VALUE #(
          row_number    = 0
          status        = 'S'
          message_type  = 'S'
          message       = 'No data processed'
        ) ) TO result.
    ELSE.
      result = VALUE #( FOR ls IN lt_result
                        ( %cid = ls_action_key-%cid
                          %param = ls ) ).
    ENDIF.

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.
