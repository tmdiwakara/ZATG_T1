*&---------------------------------------------------------------------*
*& Enhancement MDM-MDA-E-E0001 - Behavior Implementation               *
*&---------------------------------------------------------------------*
*& Title        :  Assortment & Listing at Brand Level
*& Item Ref     :  MDM-MDA-E-E0001
*& Date         :  21/08/2025
*& Author       :  Ishara Maduranga/TM6753
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*

CLASS lhc_Z_R_MDA_MATERIAL_ASSORTMEN DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF lty_excel_data,
             file_type    TYPE char3,
             row_number   TYPE i,
             matnr        TYPE matnr,
             asort        TYPE asort,
             listing_type TYPE char1,
             vendor_name  TYPE char35,
             brand_name   TYPE char30,
           END OF lty_excel_data.
    TYPES: ltt_excel_data TYPE TABLE OF lty_excel_data.
    TYPES: ltt_excel_dd_data TYPE TABLE OF z_r_mda_material_assortment.

    TYPES: BEGIN OF lty_error_log,
             row_number    TYPE i,
             material      TYPE matnr,
             assortment    TYPE asort,
             listing_type  TYPE char1,
             error_message TYPE string,
           END OF lty_error_log.
    TYPES: ltt_error_log TYPE TABLE OF lty_error_log.

    TYPES: BEGIN OF lty_mapped_data,
             cid_ref      TYPE sy-tabix,
             file_type    TYPE char3,
             matnr        TYPE matnr,
             asort        TYPE asort,
             listing_type TYPE char1,
           END OF lty_mapped_data.
    TYPES: ltt_mapped_data TYPE TABLE OF lty_mapped_data.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_mda_material_assortment RESULT result.

    METHODS listing FOR MODIFY
      IMPORTING keys FOR ACTION z_r_mda_material_assortment~listing.

    METHODS LoadExcelContent FOR MODIFY
      IMPORTING keys FOR ACTION z_r_mda_material_assortment~LoadExcelContent.

    " Private methods for validation and processing using CDS views
    METHODS: validate_material_cds
      IMPORTING iv_matnr        TYPE matnr
      RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_assortment_cds
        IMPORTING iv_asort        TYPE asort
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_assortment_cds_dlist
        IMPORTING iv_asort        TYPE asort
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_assortment_type_cds
        IMPORTING iv_asort        TYPE asort
        EXPORTING ev_sonut        TYPE char1
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_vendor_cds
        IMPORTING iv_vendor_name  TYPE char35
        EXPORTING ev_lifnr        TYPE lifnr
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_brand_cds
        IMPORTING iv_brand_name   TYPE char30
                  iv_matnr        TYPE matnr
        EXPORTING ev_brand_id     TYPE char30
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_listing_type
        IMPORTING iv_listing_type TYPE char1
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_excel_data
        IMPORTING it_excel_data TYPE ltt_excel_data
        EXPORTING et_error_log  TYPE ltt_error_log
                  et_valid_data TYPE ltt_excel_data,

*      insert_valid_data
*        IMPORTING it_valid_data type ltt_excel_data,


      process_listing
        IMPORTING it_excel_data TYPE ltt_excel_dd_data, ""ltt_excel_data,
*                  it_mapped_data TYPE ltt_mapped_data,
      process_delisting
*        IMPORTING it_excel_data TYPE ltt_excel_data,
        IMPORTING it_excel_data TYPE ltt_excel_dd_data,
*                  it_mapped_data TYPE ltt_mapped_data,

      process_general_delisting
*        IMPORTING it_excel_data TYPE ltt_excel_data,
        IMPORTING it_excel_data TYPE ltt_excel_dd_data,

      process_relisting
*        IMPORTING it_excel_data TYPE ltt_excel_data,
        IMPORTING it_excel_data TYPE ltt_excel_dd_data,

      process_rack_jobber_creation
*        IMPORTING it_excel_data TYPE ltt_excel_data,
        IMPORTING it_excel_data TYPE ltt_excel_dd_data,

      process_rack_jobber_delisting
*        IMPORTING it_excel_data TYPE ltt_excel_data,
        IMPORTING it_excel_data TYPE ltt_excel_dd_data,

      process_rack_jobber_relisting
*        IMPORTING it_excel_data TYPE ltt_excel_data,
        IMPORTING it_excel_data TYPE ltt_excel_dd_data,

*      send_error_email
*        IMPORTING it_error_log TYPE ltt_error_log,
*
*      send_success_email
*        IMPORTING iv_total_records   TYPE i
*                  iv_success_records TYPE i,

      prepare_frontend_response
        IMPORTING it_error_log     TYPE ltt_error_log
                  iv_success_count TYPE i
                  iv_total_count   TYPE i
        EXPORTING es_response      TYPE REF TO data,

      update_z_table
        IMPORTING lt_status TYPE zassortmentdata_t.

ENDCLASS.

CLASS lhc_Z_R_MDA_MATERIAL_ASSORTMEN IMPLEMENTATION.

  METHOD get_instance_authorizations.
    DATA lv_user TYPE syuname.
    lv_user = sy-uname.
  ENDMETHOD.

  METHOD listing.
    " Main entry point for listing operations
    DATA: lt_excel_data TYPE ltt_excel_data.

    " Process each key and perform listing operation
    LOOP AT keys INTO DATA(ls_key).
      " Additional logic for listing action can be added here
    ENDLOOP.
  ENDMETHOD.

  METHOD LoadExcelContent.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Load Excel Content and Process
    DATA lt_material_assort_data TYPE TABLE OF z_r_mda_material_assortment.
    DATA lt_create_records   TYPE TABLE FOR CREATE z_r_mda_material_assortment.
    DATA lt_mapped_info      TYPE RESPONSE FOR MAPPED z_r_mda_material_assortment.
    DATA lt_reported         TYPE RESPONSE FOR REPORTED z_r_mda_material_assortment.
    DATA lt_failed           TYPE RESPONSE FOR FAILED z_r_mda_material_assortment.
    DATA lv_cutoffdate       TYPE timestamp.
    DATA: lv_line_count TYPE i.
    DATA: lt_excel_data TYPE ltt_excel_data.
    DATA: lt_error_log TYPE ltt_error_log.
    DATA: lt_valid_data TYPE ltt_excel_data.
    DATA: lv_success_count TYPE i.

    " Extract excel data
    zcl_ca_extract_excel_data=>readexceldata(
      EXPORTING
        iv_ricef_id   = keys[ 1 ]-%param-ricef_id
        iv_file_id    = keys[ 1 ]-%param-file_id
        iv_table_type = 'z_r_mda_material_assortment'
        IMPORTING
        er_excel_data = DATA(lv_data)
        es_excel_info = DATA(ls_excelinfo)
    ).

    " Validate file content structure
    IF lv_data IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = 'No data found in uploaded file. Please check file format and content.' ) )
      TO lt_reported-z_r_mda_material_assortment.
      RETURN.
    ENDIF.

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lv_data->* TO <lf_t_temp_data>.
    lt_material_assort_data = CORRESPONDING #( <lf_t_temp_data> ).

    " Check if file has more than 30000 records
    lv_line_count = lines( lt_material_assort_data ).

*    IF lv_line_count > 30000.
*      " For files larger than 30,000 records - send only email
*      IF lt_material_assort_data IS NOT INITIAL.
*        " Convert to internal format with row numbers for validation
*        LOOP AT lt_material_assort_data INTO DATA(ls_temp_data).
*          APPEND VALUE #(
*            file_type = ls_temp_data-FileType
*            row_number = sy-tabix
*            matnr = ls_temp_data-material
*            asort = ls_temp_data-Assortment
*            listing_type = ls_temp_data-TypeOfListing
*            vendor_name = ls_temp_data-ExtConceVendorNme
*            brand_name = ls_temp_data-BrandName
*          ) TO lt_excel_data.
*        ENDLOOP.
*
*        " Validate all data and collect errors
*        validate_excel_data(
*          EXPORTING it_excel_data = lt_excel_data
*          IMPORTING et_error_log = lt_error_log
*                    et_valid_data = lt_valid_data
*        ).
*
*        " Send email with errors (for large files)
*        send_error_email( lt_error_log ).
*
*        " Add single error message to frontend for large file
*        APPEND VALUE #( %msg = new_message_with_text(
*          severity = if_abap_behv_message=>severity-error
*          text = |File contains { lv_line_count } records. Maximum allowed is 30,000 records. Error details sent via email.| ) )
*        TO lt_reported-z_r_mda_material_assortment.
*      ENDIF.
*      RETURN.
*    ENDIF.

    IF lt_material_assort_data IS NOT INITIAL.
      " Convert to internal format with row numbers
      LOOP AT lt_material_assort_data INTO DATA(ls_temp_data2).
        APPEND VALUE #(
          file_type = ls_temp_data2-FileType
          row_number = sy-tabix
          matnr = ls_temp_data2-material
          asort = ls_temp_data2-assortment
          listing_type = ls_temp_data2-TypeOfListing
          vendor_name = ls_temp_data2-ExtConceVendorNme
          brand_name = ls_temp_data2-brandname
        ) TO lt_excel_data.
      ENDLOOP.

      " Validate all data and collect errors
      validate_excel_data(
        EXPORTING it_excel_data = lt_excel_data
        IMPORTING et_error_log = lt_error_log
                  et_valid_data = lt_valid_data
      ).

      " CRITICAL: If there are ANY validation errors, reject the entire file
      IF lt_error_log IS NOT INITIAL.
        " Send email notification about errors
*        send_error_email( lt_error_log ).

        " Add errors to reported for frontend response
*        LOOP AT lt_error_log INTO DATA(ls_error).
*          APPEND VALUE #( %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-error
*            text = |Row { ls_error-row_number }: { ls_error-material }: { ls_error-Assortment }: { ls_error-listing_type }: { ls_error-error_message }| ) )
*          TO lt_reported-z_r_mda_material_assortment.
*        ENDLOOP.

        failed-z_r_mda_material_assortment = VALUE #( BASE failed-z_r_mda_material_assortment FOR ls_article IN lt_error_log
                                   (  %key-Material = ls_article-Material
                                      %key-Assortment    = ls_article-Assortment
                                      %key-TypeOfListing = ls_article-listing_type
                                      ) ).

        reported-z_r_mda_material_assortment = VALUE #( BASE reported-z_r_mda_material_assortment FOR ls_article IN lt_error_log
                                   (  %key-Material = ls_article-material
                                      %key-Assortment    = ls_article-Assortment
                                      %key-TypeOfListing = ls_article-listing_type
                                      %msg = new_message(
                                                     id       = 'ZATG_MDA'
                                                     number   = '002'
                                                     severity = if_abap_behv_message=>severity-error
*                                                     v1       = |/{ ls_article-row_number }/{ ls_article-material }/{ ls_article-assortment }/{ ls_article-listing_type }|
*                                                     v2       = |/{ ls_article-error_message }|
                                                     v1       = |/{ ls_article-row_number }|
                                                     v2       = |/{ ls_article-material }/{ ls_article-assortment }|
                                                     v3       = |/{ ls_article-listing_type }|
                                                     v4       = |/{ ls_article-error_message }|
                                                   ) ) ).

*        " Add rejection message
*        APPEND VALUE #( %msg = new_message_with_text(
*          severity = if_abap_behv_message=>severity-error
*          text = |File rejected due to { lines( lt_error_log ) } validation error(s). Please correct all errors and re-upload the file.| ) )
*        TO lt_reported-z_r_mda_material_assortment.
*
*        " Prepare error response for frontend
*        prepare_frontend_response(
*          EXPORTING it_error_log = lt_error_log
*                    iv_success_count = 0
*                    iv_total_count = lv_line_count
*          IMPORTING es_response = DATA(lv_error_response)
*        ).

        " Exit without processing any data
        RETURN.
      ENDIF.

      " ONLY if ALL validations pass - Process the data
      IF lt_error_log IS INITIAL AND lt_valid_data IS NOT INITIAL.
        " Create RAP entity records for managed behavior
        LOOP AT lt_valid_data INTO DATA(ls_valid_data).
*
          " Map to CDS entity structure
          APPEND VALUE #( %cid = |{ sy-tabix }| ""_ref
                         %data-FileType = ls_valid_data-file_type
                         %data-Material = ls_valid_data-matnr
                         %data-Assortment = ls_valid_data-asort
                         %data-TypeOfListing = ls_valid_data-listing_type
                         %data-ExtConceVendorNme = ls_valid_data-vendor_name
                         %data-BrandName = ls_valid_data-brand_name
                         %data-ListingProcedures = 'ZR'
                         %data-ValidFrom = sy-datum
                         %data-ValidTo = '99991231'
                         %data-ProcessingStatus = ''
                         %data-ProcessingTime = sy-uzeit
                         %data-ProcessingDate = sy-datum
                         %data-UserId = sy-uname
                       ) TO lt_create_records.
        ENDLOOP.
*
*        " Execute RAP create operation for managed behavior
*        IF lt_create_records IS NOT INITIAL.
*          MODIFY ENTITIES OF z_r_mda_material_assortment
*            ENTITY z_r_mda_material_assortment
*            CREATE FIELDS ( FileType Material Assortment TypeOfListing
*                           ExtConceVendorNme BrandName ListingProcedures
*                           ValidFrom ValidTo ProcessingStatus ProcessingTime
*                           ProcessingDate UserId )
*            WITH lt_create_records
*            MAPPED lt_mapped_info
*            REPORTED lt_reported
*            FAILED lt_failed.
*
*          " Prepare mapped data for processing status updates
*          DATA: lt_mapped_data TYPE ltt_mapped_data.
*          lt_mapped_data = CORRESPONDING #( lt_mapped_info-z_r_mda_material_assortment MAPPING
*                                    cid_ref = %cid
*                                    file_type = %key-FileType
*                                    matnr = %key-Material
*                                    asort = Assortment
*                                    listing_type = %key-TypeOfListing
*                                    ).
*
*          " Check for creation success
*          IF lt_failed IS INITIAL.
*            lv_success_count = lines( lt_create_records ).
*          ELSE.
*            " Handle creation failures
*            LOOP AT lt_failed-z_r_mda_material_assortment INTO DATA(ls_failed).
*              APPEND VALUE #( %msg = new_message_with_text(
*                severity = if_abap_behv_message=>severity-error
*                text = |Failed to create record: { ls_failed-%key-Material }| ) )
*              TO lt_reported-z_r_mda_material_assortment.
*            ENDLOOP.
*          ENDIF.
*        ENDIF.

        " Separate data by listing types for additional business logic
        DATA: lt_listing            TYPE TABLE OF z_r_mda_material_assortment,
              lt_delisting          TYPE TABLE OF z_r_mda_material_assortment,
              lt_create_data        TYPE TABLE OF z_r_mda_material_assortment,
              lt_rack_jobber_create TYPE TABLE OF z_r_mda_material_assortment,
              lt_rack_jobber_delist TYPE TABLE OF z_r_mda_material_assortment,
              lt_relisting          TYPE TABLE OF z_r_mda_material_assortment,
              lt_rack_jobber_relist TYPE TABLE OF z_r_mda_material_assortment.
*              lt_relisting          TYPE ltt_excel_data,
*              lt_rack_jobber_create TYPE ltt_excel_data,
*              lt_rack_jobber_delist TYPE ltt_excel_data,
*              lt_rack_jobber_relist TYPE ltt_excel_data. " TYPE ltt_excel_data.

        READ ENTITIES OF z_r_mda_material_assortment
        ENTITY z_r_mda_material_assortment
        ALL FIELDS
        WITH CORRESPONDING #( lt_mapped_info-z_r_mda_material_assortment )
        RESULT DATA(lt_created_entities).

        lt_create_data = CORRESPONDING #( lt_create_records ).

        " Filter data by listing types
        SORT lt_create_data BY TypeOfListing.
        LOOP AT lt_create_data INTO DATA(ls_filter_data).
          CASE ls_filter_data-TypeOfListing.
            WHEN 'L'.
*              lt_listing = CORRESPONDING #( lt_create_records ).
              APPEND ls_filter_data TO lt_listing.
            WHEN 'D'.
*              lt_delisting = CORRESPONDING #( lt_create_records ).
              APPEND ls_filter_data TO lt_delisting.
            WHEN 'R'.
              APPEND ls_filter_data TO lt_relisting.
            WHEN 'J'.
              APPEND ls_filter_data TO lt_rack_jobber_create.
            WHEN 'Y'.
              APPEND ls_filter_data TO lt_rack_jobber_delist.
            WHEN 'Z'.
              APPEND ls_filter_data TO lt_rack_jobber_relist.
          ENDCASE.
        ENDLOOP.

        " Process each type for additional business logic
        IF lt_listing IS NOT INITIAL.
          process_listing( it_excel_data = lt_listing ).
*                           it_mapped_data = lt_mapped_data ).
        ENDIF.

        IF lt_delisting IS NOT INITIAL.
          process_delisting( it_excel_data = lt_delisting ).
*                             it_mapped_data = lt_mapped_data ).
          process_general_delisting( lt_delisting ).
        ENDIF.

        IF lt_relisting IS NOT INITIAL.
          process_relisting( lt_relisting ).
        ENDIF.

        IF lt_rack_jobber_create IS NOT INITIAL.
          process_rack_jobber_creation( lt_rack_jobber_create ).
        ENDIF.

        IF lt_rack_jobber_delist IS NOT INITIAL.
          process_rack_jobber_delisting( lt_rack_jobber_delist ).
        ENDIF.

        IF lt_rack_jobber_relist IS NOT INITIAL.
          process_rack_jobber_relisting( lt_rack_jobber_relist ).
        ENDIF.
      ENDIF.

      " Report results based on actual success count from RAP operations
      DATA(lv_final_success_count) = lv_success_count.

      " Prepare success response for frontend
      prepare_frontend_response(
        EXPORTING it_error_log = lt_error_log
                  iv_success_count = lv_final_success_count
                  iv_total_count = lv_line_count
        IMPORTING es_response = DATA(lv_success_response)
      ).

      " Add success message
      APPEND VALUE #( %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-success
        text = |File successfully processed. { lv_final_success_count } records updated in Z-Table.| ) )
      TO lt_reported-z_r_mda_material_assortment.

      " Send success notification email
*      send_success_email(
*        iv_total_records = lv_line_count
*        iv_success_records = lv_final_success_count
*      ).

      " Set result for action success
      " result = VALUE #( FOR ls_key IN keys ( %cid = ls_key-%cid
      "                                       %param-message = |Successfully processed { lv_final_success_count } records| ) ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_material_cds.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Validate Material CDS
    " Validate material exists using SAP Standard CDS view
    TRY.

        DATA lv_matnrtmp TYPE char18.
        lv_matnrtmp = |{ iv_matnr ALPHA = IN }|.

        SELECT SINGLE @abap_true FROM I_Product
         WHERE Product = @lv_matnrtmp
         INTO @rv_valid.

        IF sy-subrc <> 0.
          rv_valid = abap_false.
        ENDIF.

      CATCH cx_sy_open_sql_db.
        rv_valid = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_assortment_cds.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Validate Assortment CDS Validation
    " Validate assortment exists using SAP Standard CDS view (using I_Product as alternative)
    TRY.

        IF matches( val = iv_asort regex = '^[0-9]+$' ).
          " Add leading zeros
          DATA(lv_output) = |{ iv_asort ALPHA = IN }|.
          " Alternative: lv_output = |{ CONV numc10( lv_input ) ALPHA = IN }|.
        ELSE.
          lv_output = iv_asort.
        ENDIF.

        " Since retail-specific views may not be available, we'll validate against material master
        SELECT SINGLE @abap_true FROM z_i_mda_matassort_assortvalid
          WHERE Assortment = @lv_output
          INTO @rv_valid.

        IF sy-subrc <> 0.
          rv_valid = abap_false.
        ENDIF.

      CATCH cx_sy_open_sql_db.
        rv_valid = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_assortment_cds_dlist.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Validate CDS Delist Validation
    " Validate assortment exists using SAP Standard CDS view (using I_Product as alternative)
    TRY.

        IF matches( val = iv_asort regex = '^[0-9]+$' ).
          " Add leading zeros
          DATA(lv_output) = |{ iv_asort ALPHA = IN }|.
          " Alternative: lv_output = |{ CONV numc10( lv_input ) ALPHA = IN }|.
        ELSE.
          lv_output = iv_asort.
        ENDIF.

*        " Since retail-specific views may not be available, we'll validate against material master
*        SELECT SINGLE @abap_true FROM z_i_mda_matassort_assortvalide
*          WHERE Assortment = @lv_output
*          INTO @rv_valid.

        SELECT d_list_valid_result, gd_list_valid_result, sonut_value FROM z_i_mda_matassort_assortvalide
        WHERE Assortment = @lv_output
        INTO ( @DATA(lv_dlist_valid),  @DATA(lv_gdlist_valid),  @DATA(lv_sonut_value) ). ENDSELECT.

        IF sy-subrc = 0 AND lv_dlist_valid = 'X' OR lv_gdlist_valid = 'X'.
          rv_valid = abap_true.
        ELSE.
          rv_valid = abap_false.
        ENDIF.

*        IF sy-subrc <> 0.
*          rv_valid = abap_false.
*        ENDIF.

      CATCH cx_sy_open_sql_db.
        rv_valid = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_assortment_type_cds.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Assortment Type Validation
    " Validate assortment type using standard SAP tables (using generic type validation)
    TRY.
        " Using a generic validation approach for assortment types
        IF iv_asort IS NOT INITIAL.
          ev_sonut = 'A'.  " Default type
          rv_valid = abap_true.
        ELSE.
          rv_valid = abap_false.
        ENDIF.

      CATCH cx_sy_open_sql_db.
        rv_valid = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_vendor_cds.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Vendor Validation
    " Validate vendor using SAP Standard CDS view
    TRY.
        SELECT SINGLE Supplier FROM I_Supplier
          WHERE SupplierName = @iv_vendor_name
          INTO @ev_lifnr.

        IF sy-subrc = 0.
          rv_valid = abap_true.
        ELSE.
          rv_valid = abap_false.
        ENDIF.

      CATCH cx_sy_open_sql_db.
        rv_valid = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_brand_cds.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Brand Validation
    " Validate brand using SAP Standard CDS view (using I_Product for brand information)
    TRY.
        DATA lv_matnrtmp TYPE char18.

*        SELECT SINGLE brand FROM I_BrandText
*        WHERE BrandName = @iv_brand_name
*        INTO @ev_brand_id.

        SELECT SINGLE b~Brand FROM I_Brand AS b
        INNER JOIN I_BrandText AS t ON b~Brand = t~Brand
        WHERE t~BrandName = @iv_brand_name
        INTO @ev_brand_id.

        IF sy-subrc = 0.
          lv_matnrtmp = |{ iv_matnr ALPHA = IN }|.

          SELECT SINGLE @abap_true FROM I_Product
           WHERE Product = @lv_matnrtmp AND
                 Brand   = @ev_brand_id
           INTO @rv_valid.

          IF sy-subrc = 0.
            rv_valid = abap_true.
          ELSE.
            rv_valid = abap_false.
          ENDIF.

        ELSE.
          rv_valid = abap_false.
        ENDIF.

      CATCH cx_sy_open_sql_db.
        rv_valid = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_listing_type.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Listing Type Validation
    " Validate listing type
    CASE iv_listing_type.
      WHEN 'L' OR 'D' OR 'R' OR 'J' OR 'Y' OR 'Z'.
        rv_valid = abap_true.
      WHEN OTHERS.
        rv_valid = abap_false.
    ENDCASE.
  ENDMETHOD.

  METHOD validate_excel_data.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Validate Excel Data
    DATA: lv_is_valid TYPE abap_bool VALUE abap_true.
    DATA: lt_errors  TYPE TABLE OF string,
          ls_errors  TYPE string,
          lt_message TYPE ZMATLOCKDATA_t.
    DATA: lv_lifnr TYPE lifnr.
    DATA: lv_brand_id TYPE char30,
          lt_enq      TYPE STANDARD TABLE OF zst_seqg3.

    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction.

    CLEAR: et_error_log, et_valid_data.

    " Validate Material lock status using custom function module
*    CALL FUNCTION 'ZFM_CHKMATLOCK' DESTINATION 'NONE'
*      EXPORTING
*        it_valid_data = it_excel_data
*      IMPORTING
*        et_message    = lt_message.

    IF it_excel_data IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_get_lockdata(
      EXPORTING
        it_valid_data = it_excel_data
      IMPORTING
         et_message = lt_message ).
      ENDIF.
    ENDIF.

    IF lt_message IS NOT INITIAL.
      lv_is_valid = abap_false.
      LOOP AT lt_message INTO DATA(ls_msg).
        ls_errors = ls_msg-message.
        APPEND ls_errors TO lt_errors.
      ENDLOOP.
    ENDIF.

    LOOP AT it_excel_data INTO DATA(ls_data).

      " Validate Listing Type
      IF validate_listing_type( ls_data-listing_type ) = abap_false.
        APPEND 'Invalid Type of Listing' TO lt_errors.
        lv_is_valid = abap_false.

        IF lv_is_valid = abap_false.
          IF ls_data-file_type = 'LIS'.
            " Validate Material
            IF validate_material_cds( ls_data-matnr ) = abap_false.
              APPEND 'Invalid Material' TO lt_errors.
              lv_is_valid = abap_false.
            ENDIF.

            " Validate Assortment
            IF validate_assortment_cds( ls_data-asort ) = abap_false.
              APPEND 'Invalid Assortment' TO lt_errors.
              lv_is_valid = abap_false.
            ENDIF.
          ENDIF.

          IF ls_data-file_type = 'EXT'.
            " Validate Material
            IF validate_material_cds( ls_data-matnr ) = abap_false.
              APPEND 'Invalid Material' TO lt_errors.
              lv_is_valid = abap_false.
            ENDIF.

            " Validate Assortment
            IF validate_assortment_cds( ls_data-asort ) = abap_false.
              APPEND 'Invalid Assortment' TO lt_errors.
              lv_is_valid = abap_false.
            ENDIF.

            " Validate Vendor
            IF ls_data-vendor_name IS INITIAL OR
               validate_vendor_cds( EXPORTING iv_vendor_name = ls_data-vendor_name
                                    IMPORTING ev_lifnr = lv_lifnr ) = abap_false.
              APPEND 'Invalid Vendor' TO lt_errors.
              lv_is_valid = abap_false.
            ENDIF.

            " Validate Brand
            IF ls_data-brand_name IS INITIAL OR
               validate_brand_cds( EXPORTING iv_brand_name = ls_data-brand_name
                                              iv_matnr = ls_data-matnr
                                  IMPORTING ev_brand_id = lv_brand_id ) = abap_false.
              APPEND 'Invalid Brand' TO lt_errors.
              lv_is_valid = abap_false.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.


      CASE ls_data-listing_type.
        WHEN 'L'. " Listing

          " Validate Material
          IF validate_material_cds( ls_data-matnr ) = abap_false.
            APPEND 'Invalid Material' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Assortment
          IF validate_assortment_cds( ls_data-asort ) = abap_false.
            APPEND 'Invalid Assortment' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Listing Type
          IF validate_listing_type( ls_data-listing_type ) = abap_false.
            APPEND 'Invalid Type of Listing' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

        WHEN 'D'. " D-Listin

          " Validate Material
          IF validate_material_cds( ls_data-matnr ) = abap_false.
            APPEND 'Invalid Material' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Assortment
          IF validate_assortment_cds_dlist( ls_data-asort ) = abap_false.
            APPEND 'Invalid Assortment' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Listing Type
          IF validate_listing_type( ls_data-listing_type ) = abap_false.
            APPEND 'Invalid Type of Listing' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

        WHEN 'R'. " R-Listin

          " Validate Material
          IF validate_material_cds( ls_data-matnr ) = abap_false.
            APPEND 'Invalid Material' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Assortment
          IF validate_assortment_cds_dlist( ls_data-asort ) = abap_false.
            APPEND 'Invalid Assortment' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Listing Type
          IF validate_listing_type( ls_data-listing_type ) = abap_false.
            APPEND 'Invalid Type of Listing' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

        WHEN 'J'. " External Concession (Rack Jobber module) - Creation

          " Validate Material
          IF validate_material_cds( ls_data-matnr ) = abap_false.
            APPEND 'Invalid Material' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Assortment
          IF validate_assortment_cds_dlist( ls_data-asort ) = abap_false.
            APPEND 'Invalid Assortment' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Listing Type
          IF validate_listing_type( ls_data-listing_type ) = abap_false.
            APPEND 'Invalid Type of Listing' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Vendor
          IF ls_data-vendor_name IS INITIAL OR
             validate_vendor_cds( EXPORTING iv_vendor_name = ls_data-vendor_name
                                  IMPORTING ev_lifnr = lv_lifnr ) = abap_false.
            APPEND 'Invalid Vendor' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Brand
          IF ls_data-brand_name IS INITIAL OR
             validate_brand_cds( EXPORTING iv_brand_name = ls_data-brand_name
                                            iv_matnr = ls_data-matnr
                                IMPORTING ev_brand_id = lv_brand_id ) = abap_false.
            APPEND 'Invalid Brand' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

        WHEN 'Y'. " External Concession (Rack Jobber module) – D-listing

          " Validate Material
          IF validate_material_cds( ls_data-matnr ) = abap_false.
            APPEND 'Invalid Material' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Assortment
          IF validate_assortment_cds_dlist( ls_data-asort ) = abap_false.
            APPEND 'Invalid Assortment' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Listing Type
          IF validate_listing_type( ls_data-listing_type ) = abap_false.
            APPEND 'Invalid Type of Listing' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Vendor
          IF ls_data-vendor_name IS INITIAL OR
             validate_vendor_cds( EXPORTING iv_vendor_name = ls_data-vendor_name
                                  IMPORTING ev_lifnr = lv_lifnr ) = abap_false.
            APPEND 'Invalid Vendor' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Brand
          IF ls_data-brand_name IS INITIAL OR
             validate_brand_cds( EXPORTING iv_brand_name = ls_data-brand_name
                                            iv_matnr = ls_data-matnr
                                IMPORTING ev_brand_id = lv_brand_id ) = abap_false.
            APPEND 'Invalid Brand' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

        WHEN 'Z'. " External Concession (Rack Jobber module) – D-listing

          " Validate Material
          IF validate_material_cds( ls_data-matnr ) = abap_false.
            APPEND 'Invalid Material' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Assortment
          IF validate_assortment_cds_dlist( ls_data-asort ) = abap_false.
            APPEND 'Invalid Assortment' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Listing Type
          IF validate_listing_type( ls_data-listing_type ) = abap_false.
            APPEND 'Invalid Type of Listing' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Vendor
          IF ls_data-vendor_name IS INITIAL OR
             validate_vendor_cds( EXPORTING iv_vendor_name = ls_data-vendor_name
                                  IMPORTING ev_lifnr = lv_lifnr ) = abap_false.
            APPEND 'Invalid Vendor' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

          " Validate Brand
          IF ls_data-brand_name IS INITIAL OR
             validate_brand_cds( EXPORTING iv_brand_name = ls_data-brand_name
                                            iv_matnr = ls_data-matnr
                                IMPORTING ev_brand_id = lv_brand_id ) = abap_false.
            APPEND 'Invalid Brand' TO lt_errors.
            lv_is_valid = abap_false.
          ENDIF.

      ENDCASE.

*      " Validate Material
*      IF validate_material_cds( ls_data-matnr ) = abap_false.
*        APPEND 'Invalid Material' TO lt_errors.
*        lv_is_valid = abap_false.
*      ENDIF.
*
*      " Validate Assortment
*      IF validate_assortment_cds( ls_data-asort ) = abap_false.
*        APPEND 'Invalid Assortment' TO lt_errors.
*        lv_is_valid = abap_false.
*      ENDIF.
*
*      " Validate Listing Type
*      IF validate_listing_type( ls_data-listing_type ) = abap_false.
*        APPEND 'Invalid Type of Listing' TO lt_errors.
*        lv_is_valid = abap_false.
*      ENDIF.

      " Additional validations based on listing type
*      CASE ls_data-listing_type.
*        WHEN 'J' OR 'Y' OR 'Z'. " Rack Jobber operations
*          " Validate Vendor
*          IF ls_data-vendor_name IS INITIAL OR
*             validate_vendor_cds( EXPORTING iv_vendor_name = ls_data-vendor_name
*                                  IMPORTING ev_lifnr = lv_lifnr ) = abap_false.
*            APPEND 'Invalid Vendor' TO lt_errors.
*            lv_is_valid = abap_false.
*          ENDIF.
*
*          " Validate Brand
*          IF ls_data-brand_name IS INITIAL OR
*             validate_brand_cds( EXPORTING iv_brand_name = ls_data-brand_name
*                                            iv_matnr = ls_data-matnr
*                                IMPORTING ev_brand_id = lv_brand_id ) = abap_false.
*            APPEND 'Invalid Brand' TO lt_errors.
*            lv_is_valid = abap_false.
*          ENDIF.
*      ENDCASE.

*      " Validate Assortment Type if material and assortment are valid
*      IF validate_material_cds( ls_data-matnr ) = abap_true AND
*         validate_assortment_cds( ls_data-asort ) = abap_true.
*        IF validate_assortment_type_cds( EXPORTING iv_asort = ls_data-asort
*                                        IMPORTING ev_sonut = lv_sonut ) = abap_false.
*          APPEND 'Invalid Assortment Type' TO lt_errors.
*          lv_is_valid = abap_false.
*        ENDIF.
*      ENDIF.

      " If there are validation errors, add to error log
*      IF lv_is_valid = abap_false.
      IF lt_errors IS NOT INITIAL.
        DATA: lv_error_message TYPE string.

        " Combine all error messages
        LOOP AT lt_errors INTO DATA(lv_error).
          IF lv_error_message IS INITIAL.
            lv_error_message = lv_error.
          ELSE.
            lv_error_message = |{ lv_error_message }, { lv_error }|.
          ENDIF.
          CLEAR: lv_error.
        ENDLOOP.

        APPEND VALUE #(
          row_number = ls_data-row_number
          material = ls_data-matnr
          assortment = ls_data-asort
          listing_type = ls_data-listing_type
          error_message = lv_error_message
        ) TO et_error_log.
        CLEAR: lv_error_message.
      ELSE.
        " Add to valid data
        APPEND ls_data TO et_valid_data.
      ENDIF.

      CLEAR: lt_errors, lv_is_valid.
    ENDLOOP.

*  Remove validation pass entries
    SORT et_error_log BY row_number error_message.
    DELETE et_error_log WHERE error_message IS INITIAL.

  ENDMETHOD.

*  METHOD send_error_email.
**    " Send error log via email
*  ENDMETHOD.
*
*  METHOD send_success_email.
*    " Send success notification via email
*  ENDMETHOD.

  METHOD prepare_frontend_response.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Frontend Response
    " Prepare response structure for frontend
    DATA: BEGIN OF ls_response,
            total_records     TYPE i,
            success_records   TYPE i,
            error_records     TYPE i,
            processing_status TYPE string,
            error_details     TYPE ltt_error_log,
            message           TYPE string,
          END OF ls_response.

    ls_response-total_records = iv_total_count.
    ls_response-success_records = iv_success_count.
    ls_response-error_records = lines( it_error_log ).
    ls_response-error_details = it_error_log.

    " Set processing status and message based on validation results
    IF it_error_log IS NOT INITIAL.
      " File rejected due to validation errors
      ls_response-processing_status = 'REJECTED'.
      ls_response-message = |File rejected due to { lines( it_error_log ) } validation error(s). No data was processed.|.
    ELSEIF iv_success_count > 0 AND it_error_log IS INITIAL.
      " All validations passed and data processed successfully
      ls_response-processing_status = 'SUCCESS'.
      ls_response-message = |File successfully processed. { iv_success_count } records updated in Z-Table.|.
    ELSE.
      " No data to process
      ls_response-processing_status = 'NO_DATA'.
      ls_response-message = 'No valid data found to process.'.
    ENDIF.

    " Create response reference
    CREATE DATA es_response LIKE ls_response.
    FIELD-SYMBOLS: <lf_response_data> LIKE ls_response.
    ASSIGN es_response->* TO <lf_response_data>.
    <lf_response_data> = ls_response.
  ENDMETHOD.

  METHOD process_listing.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Local Listing
*   " Process Listing (Type = L) - Business logic for listing operations

    DATA: lt_update_records TYPE TABLE FOR UPDATE z_r_mda_material_assortment,
          lt_mapped_info    TYPE RESPONSE FOR MAPPED z_r_mda_material_assortment,
          lt_reported       TYPE RESPONSE FOR REPORTED z_r_mda_material_assortment,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_mda_material_assortment,
          lt_status         TYPE zassortmentdata_t,
          lt_create_data    TYPE TABLE OF z_r_mda_material_assortment.

    DATA lo_call_transaction TYPE REF TO zcl_mda_calltransaction.

    DATA lv_process_status TYPE char1.

    CREATE OBJECT lo_call_transaction.
    IF lo_call_transaction IS BOUND.
      lo_call_transaction->call_local_listing(
    EXPORTING
      it_valid_data = it_excel_data
    IMPORTING
       et_message = DATA(lt_call_trans_msg)
       et_status  = lt_status ).
    ENDIF.

    SELECT * FROM z_i_mda_matassort_piklistdata
    FOR ALL ENTRIES IN @lt_status
    WHERE assortment = @lt_status-assortment AND
          material = @lt_status-material AND
          lastchangedon = @sy-datum
          INTO TABLE @DATA(lt_wlk1_moduleno).

    IF lt_wlk1_moduleno IS NOT INITIAL.
      LOOP AT lt_status ASSIGNING FIELD-SYMBOL(<ls_status>).
        READ TABLE lt_wlk1_moduleno INTO DATA(ls_wlk1_moduleno) WITH KEY assortment = <ls_status>-assortment
                                                                   material = <ls_status>-material.
        IF sy-subrc = 0.
          <ls_status>-assortmentmodule = ls_wlk1_moduleno-AssoertmentModule.
          <ls_status>-assortmentmodule = |{ <ls_status>-assortmentmodule ALPHA = OUT }|.
        ENDIF.
      ENDLOOP.
    ENDIF.



    IF lt_status IS NOT INITIAL.
      update_z_table( lt_status = lt_status ).
    ENDIF.

*    DATA lt_mapped_data TYPE ltt_mapped_data.
*    lt_mapped_data = CORRESPONDING #( it_mapped_data MAPPING
*                              cid_ref = cid_ref
*                              file_type = file_type
*                              matnr = matnr
*                              asort = asort
*                              listing_type = listing_type
*                              ).
*
**
*    LOOP AT lt_mapped_data INTO DATA(ls_mapped_data).
*      " Map to CDS entity structure
*      APPEND VALUE #( %cid_ref = ls_mapped_data-cid_ref
*                      %data-FileType = ls_mapped_data-file_type
*                     %data-Material = ls_mapped_data-matnr
*                     %data-Assortment = ls_mapped_data-asort
*                     %data-TypeOfListing = ls_mapped_data-listing_type
*                     %data-ProcessingStatus = lv_process_status
*                   ) TO lt_update_records.
*    ENDLOOP.
**
*    IF lt_update_records IS NOT INITIAL.
*      MODIFY ENTITIES OF z_r_mda_material_assortment
*        ENTITY z_r_mda_material_assortment
*        UPDATE FIELDS ( ProcessingStatus )
*        WITH lt_update_records
*        MAPPED lt_mapped_info
*        REPORTED lt_reported
*        FAILED lt_failed.
*
*      " Check for creation success
*      IF lt_failed IS INITIAL.
*        DATA(lv_success_count) = lines( lt_update_records ).
*      ELSE.
*        " Handle creation failures
*        LOOP AT lt_failed-z_r_mda_material_assortment INTO DATA(ls_failed).
*          APPEND VALUE #( %msg = new_message_with_text(
*            severity = if_abap_behv_message=>severity-error
*            text = |Failed to update record: { ls_failed-%key-Material }| ) )
*          TO lt_reported-z_r_mda_material_assortment.
*        ENDLOOP.
*      ENDIF.
*    ENDIF.

*    data lt_bdcmsgcoll TYPE TABLE OF bdcmsgcoll.
*
*    LOOP AT it_excel_data INTO DATA(ls_data).
*      " Validate material using CDS
*      IF validate_material_cds( ls_data-Material ) = abap_false.
*        CONTINUE.
*      ENDIF.
*
*      " Validate assortment using CDS
*      IF validate_assortment_cds( ls_data-Assortment ) = abap_false.
*        CONTINUE.
*      ENDIF.
*
*      " Validate assortment type using CDS
*      DATA: lv_sonut TYPE char1.
*      IF validate_assortment_type_cds( EXPORTING iv_asort = ls_data-Assortment
*                                      IMPORTING ev_sonut = lv_sonut ) = abap_false.
*        CONTINUE.
*      ENDIF.
*    ENDLOOP.
  ENDMETHOD.

  METHOD process_delisting.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Local Delisting
    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction.
    DATA: lv_moduletext TYPE c LENGTH 40."" 26.
    DATA: lt_excel_datatmp  TYPE ltt_excel_dd_data,
          lt_excel_datatmp1 TYPE ltt_excel_dd_data,
          lt_status         TYPE zassortmentdata_t,
          lt_delisting      TYPE ltt_excel_dd_data,
          ls_delisting      TYPE z_r_mda_material_assortment,
          lt_gendelisting   TYPE ltt_excel_dd_data,
          ls_gendelisting   TYPE z_r_mda_material_assortment,
          lt_listing_data   TYPE TABLE OF z_i_mda_matassort_lrelisting.

    DATA: lv_matnr         TYPE c LENGTH 18.

    lt_excel_datatmp[] = it_excel_data[].
    lt_excel_datatmp1[] = it_excel_data[].

    "--------------------Process File data to add Module Description-----------------------
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_datafile>).
      lv_moduletext = |Excl Mod for { <lf_excel_datafile>-Assortment } { sy-datum }|.
      <lf_excel_datafile>-ModuleDescription = lv_moduletext.

      IF matches( val = <lf_excel_datafile>-Assortment regex = '^[0-9]+$' ). " Add leading zeros
        <lf_excel_datafile>-Assortment = |{ <lf_excel_datafile>-Assortment ALPHA = IN }|.
      ENDIF.
      lv_matnr = |{ <lf_excel_datafile>-material ALPHA = IN }|. " Add leading zeros
      <lf_excel_datafile>-material = lv_matnr.
    ENDLOOP.

    "--------------------Fetch Sount data to split data for De-listing and General De-listing-----------------------
    SELECT Assortment_id, sonut_value FROM z_i_mda_matassort_assortvalide
    FOR ALL ENTRIES IN @lt_excel_datatmp
       WHERE Assortment = @lt_excel_datatmp-Assortment
       INTO TABLE @DATA(it_sount_data).


    "--------------------Split data for De-listing and General De-listing-----------------------
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_sount_data>).""INTO DATA(ls_data).
      READ TABLE it_sount_data INTO DATA(ls_sonut) WITH KEY Assortment_id = <lf_excel_sount_data>-Assortment.
      IF sy-subrc = 0.
        CASE ls_sonut-sonut_value.
          WHEN 'A' OR 'B'.
            MOVE-CORRESPONDING <lf_excel_sount_data> TO ls_delisting.
            APPEND ls_delisting TO lt_delisting.
          WHEN 'C'.
            MOVE-CORRESPONDING <lf_excel_sount_data> TO ls_gendelisting.
            APPEND ls_gendelisting TO lt_gendelisting.
          WHEN OTHERS.
        ENDCASE.
      ENDIF.
    ENDLOOP.

*    "--------------------Process File data to add Module Description-----------------------
*    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_datafile>).
*      lv_moduletext = |Excl Mod for { <lf_excel_datafile>-Assortment } { sy-datum }|.
*      <lf_excel_datafile>-ModuleDescription = lv_moduletext.
**      <lf_excel_data>-AssortmentModule = lv_assot_module.
*
*      IF matches( val = <lf_excel_datafile>-Assortment regex = '^[0-9]+$' ). " Add leading zeros
*        <lf_excel_datafile>-Assortment = |{ <lf_excel_datafile>-Assortment ALPHA = IN }|.
*      ENDIF.
*    ENDLOOP.

    "--------------------Get MAx assortment module number-----------------------
*    SELECT MAX( AssortmentModule ) FROM z_i_mda_material_assortment INTO @DATA(lv_assot_module)."" GROUP BY AssortmentModule.
*    IF lv_assot_module IS INITIAL.
*      lv_assot_module = '1000000001'.
*    ELSE.
*      lv_assot_module = lv_assot_module + 1.
*    ENDIF.

    "--------------------Fetch Sount data to split data for De-listing and General De-listing-----------------------
*    SELECT Assortment_id, sonut_value FROM z_i_mda_matassort_assortvalide
*    FOR ALL ENTRIES IN @lt_excel_datatmp
*       WHERE Assortment = @lt_excel_datatmp-Assortment
*       INTO TABLE @DATA(it_sount_data).
*
*    "--------------------Split data for De-listing and General De-listing-----------------------
*    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_sount_data>).""INTO DATA(ls_data).
*      READ TABLE it_sount_data INTO DATA(ls_sonut) WITH KEY Assortment_id = <lf_excel_sount_data>-Assortment.
*      IF sy-subrc = 0.
*        CASE ls_sonut-sonut_value.
*          WHEN 'A' OR 'B'.
*            MOVE-CORRESPONDING <lf_excel_sount_data> TO ls_delisting.
*            APPEND ls_delisting TO lt_delisting.
*          WHEN 'C'.
*            MOVE-CORRESPONDING <lf_excel_sount_data> TO ls_gendelisting.
*            APPEND ls_gendelisting TO lt_gendelisting.
*          WHEN OTHERS.
*        ENDCASE.
*      ENDIF.
*    ENDLOOP.


    SELECT * FROM z_i_mda_matassort_staging
        FOR ALL ENTRIES IN @lt_excel_datatmp
        WHERE material = @lt_excel_datatmp-material AND
              assortment = @lt_excel_datatmp-assortment AND
              typeoflisting = 'J'
              INTO TABLE @DATA(lt_staging_data).

    IF lt_staging_data IS NOT INITIAL.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_staging_data
      WHERE ValidFrom = @lt_staging_data-ProcessingDate AND
            material = @lt_staging_data-material AND
            assortment = @lt_staging_data-assortment AND
            Moduletype = '5'
      INTO TABLE @lt_listing_data.
    ELSE.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_excel_datatmp
      WHERE material = @lt_excel_datatmp-material AND
            assortment = @lt_excel_datatmp-assortment AND
            Moduletype = '5'
      INTO TABLE @lt_listing_data.
    ENDIF.

*    IF lines( lt_listing_data ) > 0.
*      LOOP AT lt_listing_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
*        APPEND VALUE #( material = <lf_listing_data>-Material
*                        assortment = <lf_listing_data>-Assortment
*                        assortmentmodule = <lf_listing_data>-AssoertmentModule
*                        validfrom    = <lf_listing_data>-ValidFrom
*                        validto      = sy-datum
*                        ) TO lt_excel_datatmp1.
*      ENDLOOP.
*      UNASSIGN <lf_listing_data>.
*    ENDIF.

    CLEAR lt_excel_datatmp1.
    IF lines( lt_staging_data ) > 0.
      LOOP AT lt_staging_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
        APPEND VALUE #( material = <lf_listing_data>-Material
                        assortment = <lf_listing_data>-Assortment
                        assortmentmodule = <lf_listing_data>-AssortmentModule
*                        validfrom    = <lf_listing_data>-ValidFrom
*                        validto      = sy-datum
                        validfrom    = sy-datum
                        validto      = '99991231'
                        ) TO lt_excel_datatmp1.
      ENDLOOP.
      UNASSIGN <lf_listing_data>.
    ENDIF.

    IF lt_excel_datatmp1 IS NOT INITIAL.
      LOOP AT lt_excel_datatmp1 ASSIGNING FIELD-SYMBOL(<lf_excel_datatmp>).
        READ TABLE lt_delisting INTO DATA(ls_check) WITH KEY material = <lf_excel_datatmp>-material assortment = <lf_excel_datatmp>-assortment.
        IF sy-subrc = 0.
          <lf_excel_datatmp>-filetype = ls_check-filetype.
          <lf_excel_datatmp>-AssortmentModule = |{ <lf_excel_datatmp>-AssortmentModule ALPHA = IN }|.
          <lf_excel_datatmp>-typeoflisting = ls_check-typeoflisting.
          <lf_excel_datatmp>-moduledescription = ls_check-moduledescription.
          <lf_excel_datatmp>-inventorycheckbox = ls_check-inventorycheckbox. " Default to checked for existing products
          <lf_excel_datatmp>-ExtConceVendorNme = ls_check-ExtConceVendorNme.
          <lf_excel_datatmp>-ListingProcedures = ls_check-ListingProcedures.
          <lf_excel_datatmp>-brandname = ls_check-brandname.
          <lf_excel_datatmp>-vendor = ls_check-vendor.
*          <lf_excel_datatmp>-ValidTo = sy-datum.
          CLEAR: ls_check.
        ENDIF.
      ENDLOOP.
      UNASSIGN <lf_excel_datatmp>.
    ENDIF.

    "--------------------Call RFC-----------------------
*    IF lt_delisting IS NOT INITIAL.
    IF lt_excel_datatmp1 IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_local_dlisting(
      EXPORTING
        it_valid_data = lt_excel_datatmp1
      IMPORTING
         et_message = DATA(lt_call_trans_msg)
         et_status  = lt_status ).
      ENDIF.
    ENDIF.

    "--------------------Update Staging Table-----------------------
    IF lt_status IS NOT INITIAL.
      update_z_table( lt_status = lt_status ).
    ENDIF.

  ENDMETHOD.

  METHOD process_general_delisting.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> De-listing General
    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction.
    DATA: lv_moduletext TYPE c LENGTH 40, "" 26.
          lv_matnr      TYPE c LENGTH 18.
    DATA: lt_excel_datatmp TYPE ltt_excel_dd_data,
          lt_delisting     TYPE ltt_excel_dd_data,
          ls_delisting     TYPE z_r_mda_material_assortment,
          lt_gendelisting  TYPE ltt_excel_dd_data,
          ls_gendelisting  TYPE z_r_mda_material_assortment,
          lt_status        TYPE zassortmentdata_t.

    lt_excel_datatmp[] = it_excel_data[].

    SELECT * FROM z_i_mda_matassort_gndlelisting FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material
    INTO TABLE @DATA(lt_wlk1_data).

    "--------------------Process File data to add Module Description-----------------------
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_datafile>).
      IF matches( val = <lf_excel_datafile>-Assortment regex = '^[0-9]+$' ). " Add leading zeros
        <lf_excel_datafile>-Assortment = |{ <lf_excel_datafile>-Assortment ALPHA = IN }|.
      ENDIF.
      lv_matnr = |{ <lf_excel_datafile>-material ALPHA = IN }|. " Add leading zeros
      <lf_excel_datafile>-material = lv_matnr.

      READ TABLE lt_wlk1_data INTO DATA(ls_wlk1) WITH KEY material = <lf_excel_datafile>-material.
      IF sy-subrc = 0.
        <lf_excel_datafile>-ValidFrom = ls_wlk1-ValidFrom.
      ELSE.
        <lf_excel_datafile>-ValidFrom = sy-datum.
      ENDIF.
    ENDLOOP.

    "--------------------Fetch Sount data to split data for De-listing and General De-listing-----------------------
    SELECT Assortment_id, sonut_value FROM z_i_mda_matassort_assortvalide
    FOR ALL ENTRIES IN @lt_excel_datatmp
       WHERE Assortment = @lt_excel_datatmp-Assortment
       INTO TABLE @DATA(it_sount_data).


    "--------------------Split data for De-listing and General De-listing-----------------------
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_sount_data>).""INTO DATA(ls_data).
      READ TABLE it_sount_data INTO DATA(ls_sonut) WITH KEY Assortment_id = <lf_excel_sount_data>-Assortment.
      IF sy-subrc = 0.
        CASE ls_sonut-sonut_value.
          WHEN 'A' OR 'B'.
            MOVE-CORRESPONDING <lf_excel_sount_data> TO ls_delisting.
            APPEND ls_delisting TO lt_delisting.
          WHEN 'C'.
            MOVE-CORRESPONDING <lf_excel_sount_data> TO ls_gendelisting.
            APPEND ls_gendelisting TO lt_gendelisting.
          WHEN OTHERS.
        ENDCASE.
      ENDIF.
    ENDLOOP.

    "--------------------Process File data to add Module Description-----------------------
*    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_datafile>).
*      lv_moduletext = |Excl Mod for { <lf_excel_datafile>-Assortment } { sy-datum }|.
*      <lf_excel_datafile>-ModuleDescription = lv_moduletext.
*      <lf_excel_data>-AssortmentModule = lv_assot_module.

*      IF matches( val = <lf_excel_datafile>-Assortment regex = '^[0-9]+$' ). " Add leading zeros
*        <lf_excel_datafile>-Assortment = |{ <lf_excel_datafile>-Assortment ALPHA = IN }|.
*      ENDIF.
*
*      lv_matnr = |{ <lf_excel_datafile>-material ALPHA = IN }|. " Add leading zeros
*      <lf_excel_datafile>-material = lv_matnr.
*    ENDLOOP.


    "--------------------Call RFC-----------------------
    IF lt_gendelisting IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_general_delisting(
      EXPORTING
        it_valid_data = lt_gendelisting
      IMPORTING
         et_message = DATA(lt_call_trans_msg)
         et_status  = lt_status ).
      ENDIF.
    ENDIF.

    "--------------------Update Staging Table-----------------------
    IF lt_status IS NOT INITIAL.
      LOOP AT lt_status ASSIGNING FIELD-SYMBOL(<ls_status>).
        <ls_status>-assortmentmodule = |{ <ls_status>-assortmentmodule ALPHA = OUT }|.
      ENDLOOP.

      update_z_table( lt_status = lt_status ).
    ENDIF.

  ENDMETHOD.

  METHOD process_relisting.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Local Relisting
    DATA: lt_listing_data TYPE TABLE OF z_i_mda_matassort_lrelisting,
          lt_status       TYPE zassortmentdata_t.
    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction.

    DATA: lv_matnr        TYPE c LENGTH 18.

    DATA(lt_excel_datatmp) = it_excel_data.
    DATA(lt_excel_datatmp1) = it_excel_data.
    SORT lt_excel_datatmp BY assortment material .
    CLEAR lt_excel_datatmp1.

    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_data>).
      lv_matnr = |{ <lf_excel_data>-material ALPHA = IN }|. " Add leading zeros
      <lf_excel_data>-material = lv_matnr.
      DATA(lv_assortment) = |{ <lf_excel_data>-Assortment ALPHA = IN }|. " Add leading zeros.
      <lf_excel_data>-Assortment = lv_assortment.
    ENDLOOP.
    UNASSIGN <lf_excel_data>.

    SELECT * FROM z_i_mda_matassort_staging
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material AND
          assortment = @lt_excel_datatmp-assortment
          INTO TABLE @DATA(lt_staging_data).

    IF lt_staging_data IS NOT INITIAL.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_staging_data
      WHERE ValidFrom = @lt_staging_data-ProcessingDate AND
            material = @lt_staging_data-material AND
            assortment = @lt_staging_data-assortment
      INTO TABLE @lt_listing_data.
    ELSE.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_excel_datatmp
      WHERE material = @lt_excel_datatmp-material AND
            assortment = @lt_excel_datatmp-assortment
      INTO TABLE @lt_listing_data.
    ENDIF.

*    IF lines( lt_listing_data ) > 0.
*      LOOP AT lt_listing_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
*        APPEND VALUE #( material = <lf_listing_data>-Material
*                        assortment = <lf_listing_data>-Assortment
*                        assortmentmodule = <lf_listing_data>-AssoertmentModule
*                        validfrom    = <lf_listing_data>-ValidFrom
*                        validto      = sy-datum
*                        ) TO lt_excel_datatmp1.
*      ENDLOOP.
*      UNASSIGN <lf_listing_data>.
*    ENDIF.

    IF lines( lt_staging_data ) > 0.
      LOOP AT lt_staging_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
        APPEND VALUE #( material = <lf_listing_data>-Material
                        assortment = <lf_listing_data>-Assortment
                        assortmentmodule = <lf_listing_data>-AssortmentModule
                        validfrom    = <lf_listing_data>-ValidFrom
                        validto      = sy-datum
                        ) TO lt_excel_datatmp1.
      ENDLOOP.
      UNASSIGN <lf_listing_data>.
    ENDIF.

    IF lt_excel_datatmp1 IS NOT INITIAL.
      LOOP AT lt_excel_datatmp1 ASSIGNING FIELD-SYMBOL(<lf_excel_datatmp>).
        READ TABLE lt_excel_datatmp INTO DATA(ls_check) WITH KEY material = <lf_excel_datatmp>-material assortment = <lf_excel_datatmp>-assortment.
        IF sy-subrc = 0.
          <lf_excel_datatmp>-AssortmentModule = |{ ls_check-AssortmentModule ALPHA = IN }|.
          <lf_excel_datatmp>-filetype = ls_check-filetype.
          <lf_excel_datatmp>-typeoflisting = ls_check-typeoflisting.
          <lf_excel_datatmp>-moduledescription = ls_check-moduledescription.
          <lf_excel_datatmp>-inventorycheckbox = ls_check-inventorycheckbox. " Default to checked for existing products
          <lf_excel_datatmp>-ExtConceVendorNme = ls_check-ExtConceVendorNme.
          <lf_excel_datatmp>-ListingProcedures = ls_check-ListingProcedures.
          <lf_excel_datatmp>-brandname = ls_check-brandname.
          <lf_excel_datatmp>-vendor = ls_check-vendor.
          CLEAR: ls_check.
        ENDIF.
      ENDLOOP.
      UNASSIGN <lf_excel_datatmp>.
    ENDIF.

    "--------------------Call RFC-----------------------
    IF lt_excel_datatmp1 IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_local_rlisting(
      EXPORTING
        it_valid_data = lt_excel_datatmp1
      IMPORTING
         et_message = DATA(lt_call_trans_msg)
         et_status  = lt_status ).
      ENDIF.
    ENDIF.

    "--------------------Update Staging Table-----------------------
    IF lt_status IS NOT INITIAL.
      LOOP AT lt_status ASSIGNING FIELD-SYMBOL(<ls_status>).
        <ls_status>-assortmentmodule = |{ <ls_status>-assortmentmodule ALPHA = OUT }|.
      ENDLOOP.

      update_z_table( lt_status = lt_status ).
    ENDIF.

  ENDMETHOD.

  METHOD process_rack_jobber_creation.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Rack Jobber Creation
    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction.

    DATA: lv_inventory_chk TYPE char1,
          lv_vtext         TYPE vtext,
          lv_matnr         TYPE c LENGTH 18.

    "Copy parameter table to temp table for processing
    DATA(lt_excel_datatmp) = it_excel_data.

    "Pick fashion grade from  /UGI4/MARA_VIEW
    SELECT Material, fashionGrade FROM z_i_mda_matassort_fashgrd
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material INTO TABLE @DATA(lt_fashgrd).

    "Pick vendor code from lifnr table
    SELECT Supplier, VendorName FROM z_i_mda_matassort_venname
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE VendorName = @lt_excel_datatmp-ExtConceVendorNme
    INTO TABLE @DATA(lt_lifnr).

    "Pick brand id from I_Brand and I_BrandText table
    SELECT b~Brand, BrandName FROM I_Brand AS b
    INNER JOIN I_BrandText AS t ON b~Brand = t~Brand
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE t~BrandName = @lt_excel_datatmp-BrandName
    INTO TABLE @DATA(lt_brand_ids).

    "--------------------Process External Concession (Rack Jobber module) - Creation (Type = J)--------------------
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_data>).
      TRY.
*          SELECT SINGLE fashionGrade FROM z_i_mda_matassort_fashgrd WHERE material = @<lf_excel_data>-material INTO @DATA(lv_fashgrd).
          READ TABLE lt_fashgrd INTO DATA(ls_fashgrd) WITH KEY material = <lf_excel_data>-material.
          IF sy-subrc = 0.
            DATA(lv_fashgrd) = ls_fashgrd-fashionGrade.
          ENDIF.

          READ TABLE lt_brand_ids INTO DATA(ls_brand) WITH KEY BrandName = <lf_excel_data>-BrandName.
          IF sy-subrc = 0.
            DATA(lv_brand_id) = ls_brand-Brand.
          ENDIF.

          READ TABLE lt_lifnr INTO DATA(ls_lifnr) WITH KEY VendorName = <lf_excel_data>-ExtConceVendorNme.
          IF sy-subrc = 0.
            DATA(lv_vendor) = ls_lifnr-Supplier.
            lv_vendor = |{ lv_vendor ALPHA = OUT }|. " Remove leading zeros
          ENDIF.

          " Set inventory checkbox based on fashion grade
          IF lv_fashgrd = 'Z001'.
            <lf_excel_data>-InventoryCheckBox = ' '. " Default to checked for existing products
          ELSE.
            <lf_excel_data>-InventoryCheckBox = 'X'.  " Unchecked for non-existing
          ENDIF.

          " Set description based on fashion grade
          IF lv_fashgrd = 'Z001'.
            <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum }|.
          ELSE.
            <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum } INV|.
          ENDIF.

        CATCH cx_sy_open_sql_db." Default to checked
          <lf_excel_data>-InventoryCheckBox = ' '.
          <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum } INV|.
      ENDTRY.

      IF matches( val = <lf_excel_data>-Assortment regex = '^[0-9]+$' ). " Add leading zeros
        <lf_excel_data>-Assortment = |{ <lf_excel_data>-Assortment ALPHA = IN }|.
      ENDIF.

      lv_matnr = |{ <lf_excel_data>-material ALPHA = IN }|. " Add leading zeros
      <lf_excel_data>-material = lv_matnr.

*      "Match vendor code from lifnr table
*      READ TABLE lt_lifnr INTO DATA(ls_lifnr) WITH KEY VendorName = <lf_excel_data>-ExtConceVendorNme.
*      IF sy-subrc = 0.
*        <lf_excel_data>-Vendor = ls_lifnr-Supplier.
*        <lf_excel_data>-Vendor = |{ <lf_excel_data>-Vendor ALPHA = IN }|. " Add leading zeros
*      ENDIF.
    ENDLOOP.

    "--------------------Call RFC-----------------------
    IF lt_excel_datatmp IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_rj_create(
      EXPORTING
        it_valid_data = lt_excel_datatmp
      IMPORTING
         et_message = DATA(lt_call_trans_msg)
         et_status  = DATA(lt_status) ).
      ENDIF.
    ENDIF.

    "--------------------Update Staging Table-----------------------
    IF lt_status IS NOT INITIAL.
      update_z_table( lt_status = lt_status ).
    ENDIF.
  ENDMETHOD.

  METHOD process_rack_jobber_delisting.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Rack Jobber Delisting
    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction,
          lt_listing_data     TYPE TABLE OF z_i_mda_matassort_lrelisting.

    DATA: lv_inventory_chk TYPE char1,
          lv_vtext         TYPE vtext,
          lv_matnr         TYPE c LENGTH 18.

    "Copy parameter table to temp table for processing
    DATA(lt_excel_datatmp) = it_excel_data.
    DATA(lt_excel_datatmp1) = it_excel_data.

    "Pick fashion grade from  /UGI4/MARA_VIEW
    SELECT Material, fashionGrade FROM z_i_mda_matassort_fashgrd
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material INTO TABLE @DATA(lt_fashgrd).

    "Pick vendor code from lifnr table
    SELECT Supplier, VendorName FROM z_i_mda_matassort_venname
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE VendorName = @lt_excel_datatmp-ExtConceVendorNme
    INTO TABLE @DATA(lt_lifnr).

    "Pick brand id from I_Brand and I_BrandText table
    SELECT b~Brand, BrandName FROM I_Brand AS b
    INNER JOIN I_BrandText AS t ON b~Brand = t~Brand
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE t~BrandName = @lt_excel_datatmp-BrandName
    INTO TABLE @DATA(lt_brand_ids).

    "--------------------Process External Concession (Rack Jobber module) - Creation (Type = J)--------------------
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_data>).
      TRY.
*          SELECT SINGLE fashionGrade FROM z_i_mda_matassort_fashgrd WHERE material = @<lf_excel_data>-material INTO @DATA(lv_fashgrd).
          READ TABLE lt_fashgrd INTO DATA(ls_fashgrd) WITH KEY material = <lf_excel_data>-material.
          IF sy-subrc = 0.
            DATA(lv_fashgrd) = ls_fashgrd-fashionGrade.
          ENDIF.

          READ TABLE lt_lifnr INTO DATA(ls_lifnr) WITH KEY VendorName = <lf_excel_data>-ExtConceVendorNme.
          IF sy-subrc = 0.
            DATA(lv_vendor) = ls_lifnr-Supplier.
            lv_vendor = |{ lv_vendor ALPHA = OUT }|. " Remove leading zeros
          ENDIF.

          READ TABLE lt_brand_ids INTO DATA(ls_brand) WITH KEY BrandName = <lf_excel_data>-BrandName.
          IF sy-subrc = 0.
            DATA(lv_brand_id) = ls_brand-Brand.
          ENDIF.

          " Set inventory checkbox based on fashion grade
          IF lv_fashgrd = 'Z001'.
            <lf_excel_data>-InventoryCheckBox = ' '. " Default to checked for existing products
          ELSE.
            <lf_excel_data>-InventoryCheckBox = 'X'.  " Unchecked for non-existing
          ENDIF.

          " Set description based on fashion grade
          IF lv_fashgrd = 'Z001'.
            <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum }|.
          ELSE.
            <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum } INV|.
          ENDIF.

        CATCH cx_sy_open_sql_db." Default to checked
          <lf_excel_data>-InventoryCheckBox = ' '.
          <lf_excel_data>-ModuleDescription = |EXT CON { <lf_excel_data>-ExtConceVendorNme } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum } INV|.
      ENDTRY.

      IF matches( val = <lf_excel_data>-Assortment regex = '^[0-9]+$' ). " Add leading zeros
        <lf_excel_data>-Assortment = |{ <lf_excel_data>-Assortment ALPHA = IN }|.
      ENDIF.

      lv_matnr = |{ <lf_excel_data>-material ALPHA = IN }|. " Add leading zeros
      <lf_excel_data>-material = lv_matnr.

      "Match vendor code from lifnr table
      READ TABLE lt_lifnr INTO DATA(ls_lifnrt) WITH KEY VendorName = <lf_excel_data>-ExtConceVendorNme.
      IF sy-subrc = 0.
        <lf_excel_data>-Vendor = ls_lifnrt-Supplier.
        <lf_excel_data>-Vendor = |{ <lf_excel_data>-Vendor ALPHA = IN }|. " Add leading zeros
      ENDIF.
    ENDLOOP.


    SELECT * FROM z_i_mda_matassort_staging
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material AND
          assortment = @lt_excel_datatmp-assortment AND
          typeoflisting = 'J'
          INTO TABLE @DATA(lt_staging_data).

    IF lt_staging_data IS NOT INITIAL.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_staging_data
      WHERE ValidFrom = @lt_staging_data-ProcessingDate AND
            material = @lt_staging_data-material AND
            assortment = @lt_staging_data-assortment AND
            Moduletype = '5'
      INTO TABLE @lt_listing_data.
    ELSE.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_excel_datatmp
      WHERE material = @lt_excel_datatmp-material AND
            assortment = @lt_excel_datatmp-assortment AND
            Moduletype = '5'
      INTO TABLE @lt_listing_data.
    ENDIF.

*    IF lines( lt_listing_data ) > 0.
*      LOOP AT lt_listing_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
*        APPEND VALUE #( material = <lf_listing_data>-Material
*                        assortment = <lf_listing_data>-Assortment
*                        assortmentmodule = <lf_listing_data>-AssoertmentModule
*                        validfrom    = <lf_listing_data>-ValidFrom
*                        validto      = sy-datum
*                        ) TO lt_excel_datatmp1.
*      ENDLOOP.
*      UNASSIGN <lf_listing_data>.
*    ENDIF.

    CLEAR lt_excel_datatmp1.
    IF lines( lt_staging_data ) > 0.
      LOOP AT lt_staging_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
        APPEND VALUE #( material = <lf_listing_data>-Material
                        assortment = <lf_listing_data>-Assortment
                        assortmentmodule = <lf_listing_data>-AssortmentModule
*                        validfrom    = <lf_listing_data>-ValidFrom
*                        validto      = sy-datum
                        validfrom    = sy-datum
                        validto      = '99991231'
                        ) TO lt_excel_datatmp1.
      ENDLOOP.
      UNASSIGN <lf_listing_data>.
    ENDIF.

    IF lt_excel_datatmp1 IS NOT INITIAL.
      LOOP AT lt_excel_datatmp1 ASSIGNING FIELD-SYMBOL(<lf_excel_datatmp>).
        READ TABLE lt_excel_datatmp INTO DATA(ls_check) WITH KEY material = <lf_excel_datatmp>-material assortment = <lf_excel_datatmp>-assortment.
        IF sy-subrc = 0.
          <lf_excel_datatmp>-AssortmentModule = |{ <lf_excel_datatmp>-AssortmentModule ALPHA = IN }|.
          <lf_excel_datatmp>-filetype = ls_check-filetype.
          <lf_excel_datatmp>-typeoflisting = ls_check-typeoflisting.
          <lf_excel_datatmp>-moduledescription = ls_check-moduledescription.
          <lf_excel_datatmp>-inventorycheckbox = ls_check-inventorycheckbox. " Default to checked for existing products
          <lf_excel_datatmp>-ExtConceVendorNme = ls_check-ExtConceVendorNme.
          <lf_excel_datatmp>-ListingProcedures = ls_check-ListingProcedures.
          <lf_excel_datatmp>-brandname = ls_check-brandname.
          <lf_excel_datatmp>-vendor = ls_check-vendor.
*          <lf_excel_datatmp>-ValidTo = sy-datum.
          CLEAR: ls_check.
        ENDIF.
      ENDLOOP.
      UNASSIGN <lf_excel_datatmp>.
    ENDIF.


    "--------------------Call RFC-----------------------
    IF lt_excel_datatmp1 IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_rj_delist(
      EXPORTING
        it_valid_data = lt_excel_datatmp1
      IMPORTING
         et_message = DATA(lt_call_trans_msg)
         et_status  = DATA(lt_status) ).
      ENDIF.
    ENDIF.

    "--------------------Update Staging Table-----------------------
    IF lt_status IS NOT INITIAL.
      update_z_table( lt_status = lt_status ).
    ENDIF.
  ENDMETHOD.

  METHOD process_rack_jobber_relisting.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Rack Jobber Relisting
    DATA: lt_listing_data TYPE TABLE OF z_i_mda_matassort_lrelisting,
          lt_status       TYPE zassortmentdata_t.
    DATA: lo_call_transaction TYPE REF TO zcl_mda_calltransaction.

    DATA: lv_matnr        TYPE c LENGTH 18.

    DATA(lt_excel_datatmp) = it_excel_data.
    DATA(lt_excel_datatmp1) = it_excel_data.
    SORT lt_excel_datatmp BY assortment material .
    CLEAR lt_excel_datatmp1.

    "Pick fashion grade from  /UGI4/MARA_VIEW
    SELECT Material, fashionGrade FROM z_i_mda_matassort_fashgrd
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material INTO TABLE @DATA(lt_fashgrd).

    "Pick vendor code from lifnr table
    SELECT Supplier, VendorName FROM z_i_mda_matassort_venname
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE VendorName = @lt_excel_datatmp-ExtConceVendorNme
    INTO TABLE @DATA(lt_lifnr).

    "Pick brand id from I_Brand and I_BrandText table
    SELECT b~Brand, BrandName FROM I_Brand AS b
    INNER JOIN I_BrandText AS t ON b~Brand = t~Brand
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE t~BrandName = @lt_excel_datatmp-BrandName
    INTO TABLE @DATA(lt_brand_ids).

    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_data>).
      READ TABLE lt_fashgrd INTO DATA(ls_fashgrd) WITH KEY material = <lf_excel_data>-material.
      IF sy-subrc = 0.
        DATA(lv_fashgrd) = ls_fashgrd-fashionGrade.
      ENDIF.

      READ TABLE lt_lifnr INTO DATA(ls_lifnr) WITH KEY VendorName = <lf_excel_data>-ExtConceVendorNme.
      IF sy-subrc = 0.
        DATA(lv_vendor) = ls_lifnr-Supplier.
        lv_vendor = |{ lv_vendor ALPHA = OUT }|. " Remove leading zeros
      ENDIF.

      READ TABLE lt_brand_ids INTO DATA(ls_brand) WITH KEY BrandName = <lf_excel_data>-BrandName.
      IF sy-subrc = 0.
        DATA(lv_brand_id) = ls_brand-Brand.
      ENDIF.

      " Set inventory checkbox based on fashion grade
      IF lv_fashgrd = 'Z001'.
        <lf_excel_data>-InventoryCheckBox = ' '. " Default to checked for existing products
      ELSE.
        <lf_excel_data>-InventoryCheckBox = 'X'.  " Unchecked for non-existing
      ENDIF.

      " Set description based on fashion grade
      IF lv_fashgrd = 'Z001'.
        <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum }|.
      ELSE.
        <lf_excel_data>-ModuleDescription = |EXT CON { lv_vendor } { lv_brand_id } { <lf_excel_data>-Assortment } { sy-datum }|.
      ENDIF.

      lv_matnr = |{ <lf_excel_data>-material ALPHA = IN }|. " Add leading zeros
      <lf_excel_data>-material = lv_matnr.

      DATA(lv_assortment) = |{ <lf_excel_data>-Assortment ALPHA = IN }|. " Add leading zeros.
      <lf_excel_data>-Assortment = lv_assortment.

      <lf_excel_data>-vendor = |{ <lf_excel_data>-vendor ALPHA = IN }|.
    ENDLOOP.
    UNASSIGN <lf_excel_data>.

    SELECT * FROM z_i_mda_matassort_staging
    FOR ALL ENTRIES IN @lt_excel_datatmp
    WHERE material = @lt_excel_datatmp-material AND
          assortment = @lt_excel_datatmp-assortment AND
          typeoflisting = 'J'
          INTO TABLE @DATA(lt_staging_data).

    IF lt_staging_data IS NOT INITIAL.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_staging_data
      WHERE ValidFrom = @lt_staging_data-ProcessingDate AND
            material = @lt_staging_data-material AND
            assortment = @lt_staging_data-assortment AND
            Moduletype = '5'
      INTO TABLE @lt_listing_data.
    ELSE.
      SELECT * FROM z_i_mda_matassort_lrelisting
      FOR ALL ENTRIES IN @lt_excel_datatmp
      WHERE material = @lt_excel_datatmp-material AND
            assortment = @lt_excel_datatmp-assortment AND
            Moduletype = '5'
      INTO TABLE @lt_listing_data.
    ENDIF.

*    IF lines( lt_listing_data ) > 0.
*      LOOP AT lt_listing_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
*        APPEND VALUE #( material = <lf_listing_data>-Material
*                        assortment = <lf_listing_data>-Assortment
*                        assortmentmodule = <lf_listing_data>-AssoertmentModule
*                        validfrom    = <lf_listing_data>-ValidFrom
*                        validto      = sy-datum
*                        ) TO lt_excel_datatmp1.
*      ENDLOOP.
*      UNASSIGN <lf_listing_data>.
*    ENDIF.

    IF lines( lt_staging_data ) > 0.
      LOOP AT lt_staging_data ASSIGNING FIELD-SYMBOL(<lf_listing_data>).
        APPEND VALUE #( material = <lf_listing_data>-Material
                        assortment = <lf_listing_data>-Assortment
                        assortmentmodule = <lf_listing_data>-AssortmentModule
                        validfrom    = <lf_listing_data>-ValidFrom
                        validto      = sy-datum
                        ) TO lt_excel_datatmp1.
      ENDLOOP.
      UNASSIGN <lf_listing_data>.
    ENDIF.

    IF lt_excel_datatmp1 IS NOT INITIAL.
      LOOP AT lt_excel_datatmp1 ASSIGNING FIELD-SYMBOL(<lf_excel_datatmp>).
        READ TABLE lt_excel_datatmp INTO DATA(ls_check) WITH KEY material = <lf_excel_datatmp>-material assortment = <lf_excel_datatmp>-assortment.
        IF sy-subrc = 0.
          <lf_excel_datatmp>-AssortmentModule = |{ <lf_excel_datatmp>-AssortmentModule ALPHA = IN }|.
          <lf_excel_datatmp>-filetype = ls_check-filetype.
          <lf_excel_datatmp>-typeoflisting = ls_check-typeoflisting.
          <lf_excel_datatmp>-moduledescription = ls_check-moduledescription.
          <lf_excel_datatmp>-inventorycheckbox = ls_check-inventorycheckbox. " Default to checked for existing products
          <lf_excel_datatmp>-ExtConceVendorNme = ls_check-ExtConceVendorNme.
          <lf_excel_datatmp>-ListingProcedures = ls_check-ListingProcedures.
          <lf_excel_datatmp>-brandname = ls_check-brandname.
          <lf_excel_datatmp>-vendor = ls_check-vendor.
*          <lf_excel_datatmp>-ValidTo = '99991231'.
          CLEAR: ls_check.
        ENDIF.
      ENDLOOP.
      UNASSIGN <lf_excel_datatmp>.
    ENDIF.

    "--------------------Call RFC-----------------------
    IF lt_excel_datatmp1 IS NOT INITIAL.
      CREATE OBJECT lo_call_transaction.
      IF lo_call_transaction IS BOUND.
        lo_call_transaction->call_rj_relisting(
      EXPORTING
        it_valid_data = lt_excel_datatmp1
      IMPORTING
         et_message = DATA(lt_call_trans_msg)
         et_status  = lt_status ).
      ENDIF.
    ENDIF.

    "--------------------Update Staging Table-----------------------
    IF lt_status IS NOT INITIAL.
      update_z_table( lt_status = lt_status ).
    ENDIF.
  ENDMETHOD.

  METHOD update_z_table.">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Update Staging Table
    DATA lt_material_assort_data TYPE TABLE OF z_r_mda_material_assortment.
    DATA lt_create_records   TYPE TABLE FOR CREATE z_r_mda_material_assortment.
    DATA lt_mapped_info      TYPE RESPONSE FOR MAPPED z_r_mda_material_assortment.
    DATA lt_reported         TYPE RESPONSE FOR REPORTED z_r_mda_material_assortment.
    DATA lt_failed           TYPE RESPONSE FOR FAILED z_r_mda_material_assortment.

    LOOP AT lt_status INTO DATA(ls_valid_data).
      " Map to CDS entity structure
      APPEND VALUE #( %cid = |{ sy-tabix }|
                     %data-FileType = 'LIS'
                     %data-Material = ls_valid_data-Material
                     %data-Assortment = ls_valid_data-Assortment
                     %data-TypeOfListing = ls_valid_data-TypeOfListing
                     %data-ExtConceVendorNme = ls_valid_data-ExtConceVendorNme
                     %data-Vendor = ls_valid_data-Vendor
                     %data-AssortmentModule = ls_valid_data-AssortmentModule
                     %data-moduleDescription = ls_valid_data-ModuleDescription
                     %data-BrandName = ls_valid_data-BrandName
                     %data-InventoryCheckBox = ls_valid_data-InventoryCheckBox
                     %data-ListingProcedures = 'ZR'
                     %data-ValidFrom = ls_valid_data-validfrom
                     %data-ValidTo = ls_valid_data-validto
                     %data-ProcessingStatus = ls_valid_data-ProcessingStatus
                     %data-ProcessingTime = sy-uzeit
                     %data-ProcessingDate = sy-datum
                     %data-UserId = sy-uname
                   ) TO lt_create_records.
    ENDLOOP.

    IF lt_create_records IS NOT INITIAL.
      MODIFY ENTITIES OF z_r_mda_material_assortment IN LOCAL MODE
        ENTITY z_r_mda_material_assortment
*        CREATE FROM lt_create_records
        CREATE FIELDS ( FileType Material Assortment TypeOfListing
                       ExtConceVendorNme Vendor AssortmentModule moduleDescription
                        BrandName InventoryCheckBox ListingProcedures
                       ValidFrom ValidTo ProcessingStatus ProcessingTime
                       ProcessingDate UserId )
        WITH lt_create_records
        MAPPED lt_mapped_info
        REPORTED lt_reported
        FAILED lt_failed.

      " Check for creation success
      IF lt_failed IS INITIAL.
        DATA(lv_success_count) = lines( lt_create_records ).
      ELSE.
        " Handle creation failures
        LOOP AT lt_failed-z_r_mda_material_assortment INTO DATA(ls_failed).
          APPEND VALUE #( %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = |Failed to create record: { ls_failed-%key-Material }| ) )
          TO lt_reported-z_r_mda_material_assortment.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
