CLASS lhc_productregistration DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS processexcel FOR MODIFY
      IMPORTING keys FOR ACTION productregistration~processexcel RESULT result.

    METHODS downloadtemplate FOR MODIFY
      IMPORTING keys FOR ACTION productregistration~downloadtemplate RESULT result.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR productregistration RESULT result.

ENDCLASS.

CLASS lhc_productregistration IMPLEMENTATION.

  METHOD processexcel.
    READ TABLE keys INDEX 1 INTO DATA(ls_action_key).

    TYPES ty_matnr18 TYPE c LENGTH 18.

    DATA: lt_prod_reg      TYPE TABLE OF zprodreg,
          ls_prod_reg      TYPE zprodreg,
          lt_excel_data    TYPE TABLE OF z_a_ptp_prodreg_excel,
          lv_file_id       TYPE sysuuid_x16,
          lv_is_test_run   TYPE abap_boolean,
          lv_row_count     TYPE i,
          lv_success_count TYPE i,
          lv_error_count   TYPE i,
          lv_material      TYPE ty_matnr18,
          lv_message_text  TYPE string,
          lv_field_name    TYPE string,
          lt_errors        TYPE TABLE OF string,
          lt_error_fields  TYPE TABLE OF string,
          lt_status_codes  TYPE STANDARD TABLE OF mmsta,
          lt_duplicates    TYPE SORTED TABLE OF ty_matnr18 WITH UNIQUE KEY table_line.

    " Extract parameters from the action call
    IF keys IS INITIAL.
      APPEND VALUE #( %cid             = ls_action_key-%cid
                      %param-row_number = 0
                      %param-status    = 'E'
                      %param-message_type = 'E'
                      %param-message   = 'No input parameters provided'
                      %param-field_name = 'FILE_ID' ) TO result.
      RETURN.
    ENDIF.

    " Get file ID and test run flag from parameter
    lv_file_id = ls_action_key-%param-file_id.
    lv_is_test_run = ls_action_key-%param-is_test_run.

    IF lv_file_id IS INITIAL.
      APPEND VALUE #( %cid             = ls_action_key-%cid
                      %param-row_number = 0
                      %param-status    = 'E'
                      %param-message_type = 'E'
                      %param-message   = 'File ID is missing'
                      %param-field_name = 'FILE_ID' ) TO result.
      RETURN.
    ENDIF.

    " ========================================================================
    " STEP 1: Retrieve and parse Excel data
    " ========================================================================
    TRY.
        " Use shared Excel extraction utility
        zcl_ca_extract_excel_data=>readexceldata(
          EXPORTING
            iv_ricef_id   = zcl_atg_ptp_constants=>gc_ptp_e0002  " PTP-E0002: Product Registration
            iv_file_id    = lv_file_id
            iv_table_type = 'Z_A_PTP_PRODREG_EXCEL'  " Excel template structure type
          IMPORTING
            er_excel_data = DATA(lr_data)
            es_excel_info = DATA(ls_excelinfo) ).

        " Assign data reference to field symbol
        FIELD-SYMBOLS: <lf_t_temp_data> TYPE STANDARD TABLE.
        ASSIGN lr_data->* TO <lf_t_temp_data>.

        " Map to internal table
        lt_excel_data = CORRESPONDING #( <lf_t_temp_data> ).

      CATCH cx_root INTO DATA(lx_excel_error).
        APPEND VALUE #( %cid             = ls_action_key-%cid
                        %param-row_number = 0
                        %param-status    = 'E'
                        %param-message_type = 'E'
                        %param-message   = |Excel retrieval failed: { lx_excel_error->get_text( ) }|
                        %param-field_name = 'FILE_ID' ) TO result.
        RETURN.
    ENDTRY.

    " ========================================================================
    " STEP 1.5: Load valid status codes from SAP
    " =======================================================================
    SELECT DISTINCT regstatus FROM z_i_mda_prodregstatus
      INTO TABLE @DATA(lt_valid_statuses).

    " ========================================================================
    " STEP 2: Validate and transform data
    " ========================================================================
    LOOP AT lt_excel_data FROM 1 INTO DATA(ls_excel).

      lv_row_count = sy-tabix.
      CLEAR: lt_errors, lt_error_fields, ls_prod_reg.

      " Validate Material Number
      IF ls_excel-material IS INITIAL.
        lv_message_text = 'Material is mandatory'.
        APPEND lv_message_text TO lt_errors.
        APPEND 'MATERIAL' TO lt_error_fields.
      ELSE.
        " Convert to internal format with leading zeros
        lv_material = |{ ls_excel-material ALPHA = IN }|.

        " Check if material exists in master data
        SELECT SINGLE product FROM i_product
          WHERE product = @lv_material
          INTO @DATA(lv_product).

        IF sy-subrc <> 0.
          lv_message_text = |Material { lv_material } does not exist|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'MATERIAL' TO lt_error_fields.
        ENDIF.

        " FSD Requirement: Check for duplicate line items in upload sheet
        TRY.
            INSERT lv_material INTO TABLE lt_duplicates.
          CATCH cx_sy_itab_duplicate_key.
            lv_message_text = |Duplicate material { lv_material } found in upload file|.
            APPEND lv_message_text TO lt_errors.
            APPEND 'MATERIAL' TO lt_error_fields.
        ENDTRY.
      ENDIF.

      " FSD Requirement: Validate registration status codes against SAP status master
      " Kuwait MOH
      IF ls_excel-kuwait_moh IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-kuwait_moh.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid Kuwait MOH status code: { ls_excel-kuwait_moh }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'KUWAIT_MOH' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " Kuwait PAI
      IF ls_excel-kuwait_pai IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-kuwait_pai.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid Kuwait PAI status code: { ls_excel-kuwait_pai }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'KUWAIT_PAI' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " Bahrain MOH
      IF ls_excel-bahrain_moh IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-bahrain_moh.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid Bahrain MOH status code: { ls_excel-bahrain_moh }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'BAHRAIN_MOH' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " Oman MQC
      IF ls_excel-oman_mqc IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-oman_mqc.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid Oman MQC status code: { ls_excel-oman_mqc }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'OMAN_MQC' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " UAE DM
      IF ls_excel-uae_dm IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-uae_dm.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid UAE DM status code: { ls_excel-uae_dm }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'UAE_DM' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " UAE MOIAT
      IF ls_excel-uae_moiat IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-uae_moiat.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid UAE MOIAT status code: { ls_excel-uae_moiat }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'UAE_MOIAT' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " KSA SABER
      IF ls_excel-ksa_saber IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-ksa_saber.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid KSA SABER status code: { ls_excel-ksa_saber }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'KSA_SABER' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " KSA GSO
      IF ls_excel-ksa_gso IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-ksa_gso.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid KSA GSO status code: { ls_excel-ksa_gso }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'KSA_GSO' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " KSA SFDA
      IF ls_excel-ksa_sfda IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-ksa_sfda.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid KSA SFDA status code: { ls_excel-ksa_sfda }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'KSA_SFDA' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " Qatar QOS
      IF ls_excel-qatar_qos IS NOT INITIAL.
        READ TABLE lt_valid_statuses TRANSPORTING NO FIELDS
          WITH KEY regstatus = ls_excel-qatar_qos.
        IF sy-subrc <> 0.
          lv_message_text = |Invalid Qatar QOS status code: { ls_excel-qatar_qos }|.
          APPEND lv_message_text TO lt_errors.
          APPEND 'QATAR_QOS' TO lt_error_fields.
        ENDIF.
      ENDIF.

      " Build database record if no errors
      IF lt_errors IS INITIAL.
        ls_prod_reg-material         = lv_material.
        ls_prod_reg-mmsta_kwt_moh    = ls_excel-kuwait_moh.
        ls_prod_reg-mmsta_kwt_pai    = ls_excel-kuwait_pai.
        ls_prod_reg-mmsta_bhr_moh    = ls_excel-bahrain_moh.
        ls_prod_reg-mmsta_omn_mqc    = ls_excel-oman_mqc.
        ls_prod_reg-mmsta_uae_dm     = ls_excel-uae_dm.
        ls_prod_reg-mmsta_uae_moiat  = ls_excel-uae_moiat.
        ls_prod_reg-mmsta_ksa_saber  = ls_excel-ksa_saber.
        ls_prod_reg-mmsta_ksa_gso    = ls_excel-ksa_gso.
        ls_prod_reg-mmsta_ksa_sfda   = ls_excel-ksa_sfda.
        ls_prod_reg-mmsta_qa_qos     = ls_excel-qatar_qos.
        ls_prod_reg-created_by      = sy-uname.
        ls_prod_reg-created_at      = cl_abap_context_info=>get_system_date( ).
        ls_prod_reg-last_changed_by = sy-uname.
        ls_prod_reg-last_changed_at = cl_abap_context_info=>get_system_date( ).

        APPEND ls_prod_reg TO lt_prod_reg.

        " Log success
        APPEND VALUE #( %cid               = ls_action_key-%cid
                        %param-row_number   = lv_row_count
                        %param-material     = lv_material
                        %param-kuwait_moh   = ls_excel-kuwait_moh
                        %param-kuwait_pai   = ls_excel-kuwait_pai
                        %param-bahrain_moh  = ls_excel-bahrain_moh
                        %param-oman_mqc     = ls_excel-oman_mqc
                        %param-uae_dm       = ls_excel-uae_dm
                        %param-uae_moiat    = ls_excel-uae_moiat
                        %param-ksa_saber    = ls_excel-ksa_saber
                        %param-ksa_gso      = ls_excel-ksa_gso
                        %param-ksa_sfda     = ls_excel-ksa_sfda
                        %param-qatar_qos    = ls_excel-qatar_qos
                        %param-status       = 'S'
                        %param-message_type = 'S'
                        %param-message      = 'Validated successfully'
                        %param-field_name   = '' ) TO result.
        lv_success_count = lv_success_count + 1.

      ELSE.
        " Log consolidated errors for this row
        DATA(lv_consolidated_message) = ||.
        DATA(lv_consolidated_fields) = ||.

        LOOP AT lt_errors INTO lv_message_text.
          DATA(lv_error_index) = sy-tabix.
          READ TABLE lt_error_fields INDEX lv_error_index INTO lv_field_name.

          IF lv_consolidated_message IS INITIAL.
            lv_consolidated_message = lv_message_text.
            lv_consolidated_fields = lv_field_name.
          ELSE.
            lv_consolidated_message = |{ lv_consolidated_message }; { lv_message_text }|.
            lv_consolidated_fields = |{ lv_consolidated_fields }, { lv_field_name }|.
          ENDIF.
        ENDLOOP.

        " Single error entry per row with all errors
        APPEND VALUE #( %cid               = ls_action_key-%cid
                        %param-row_number   = lv_row_count
                        %param-material     = lv_material
                        %param-kuwait_moh   = ls_excel-kuwait_moh
                        %param-kuwait_pai   = ls_excel-kuwait_pai
                        %param-bahrain_moh  = ls_excel-bahrain_moh
                        %param-oman_mqc     = ls_excel-oman_mqc
                        %param-uae_dm       = ls_excel-uae_dm
                        %param-uae_moiat    = ls_excel-uae_moiat
                        %param-ksa_saber    = ls_excel-ksa_saber
                        %param-ksa_gso      = ls_excel-ksa_gso
                        %param-ksa_sfda     = ls_excel-ksa_sfda
                        %param-qatar_qos    = ls_excel-qatar_qos
                        %param-status       = 'E'
                        %param-message_type = 'E'
                        %param-message      = lv_consolidated_message
                        %param-field_name   = lv_consolidated_fields ) TO result.
        lv_error_count = lv_error_count + 1.
      ENDIF.

    ENDLOOP.

    " ========================================================================
    " STEP 3: Update database (only if not test run)
    " ========================================================================
    IF lv_is_test_run = abap_false AND lt_prod_reg IS NOT INITIAL.
      DATA lt_update TYPE TABLE FOR UPDATE z_r_mda_prod_reg.
      lt_update = VALUE #( FOR ls_prod_reg_upd IN lt_prod_reg
        ( %key-material                 = ls_prod_reg_upd-material
          kuwaitmohregistrationstatus   = ls_prod_reg_upd-mmsta_kwt_moh
          kuwaitpairegistrationstatus   = ls_prod_reg_upd-mmsta_kwt_pai
          bahrainmohregistrationstatus  = ls_prod_reg_upd-mmsta_bhr_moh
          omanmqcregistrationstatus     = ls_prod_reg_upd-mmsta_omn_mqc
          uaedmregistrationstatus       = ls_prod_reg_upd-mmsta_uae_dm
          uaemoiatregistrationstatus    = ls_prod_reg_upd-mmsta_uae_moiat
          ksaregistrationstatussabersa  = ls_prod_reg_upd-mmsta_ksa_saber
          ksaregistrationstatusgso      = ls_prod_reg_upd-mmsta_ksa_gso
          ksaregistrationstatussfda     = ls_prod_reg_upd-mmsta_ksa_sfda
          qatarqosregistrationstatus    = ls_prod_reg_upd-mmsta_qa_qos
          lastchangedby                 = ls_prod_reg_upd-last_changed_by
          lastchangedat                 = ls_prod_reg_upd-last_changed_at ) ).

      MODIFY ENTITIES OF z_r_mda_prod_reg
        ENTITY prodreg
          UPDATE FIELDS ( kuwaitmohregistrationstatus
                           kuwaitpairegistrationstatus
                           bahrainmohregistrationstatus
                           omanmqcregistrationstatus
                           uaedmregistrationstatus
                           uaemoiatregistrationstatus
                           ksaregistrationstatussabersa
                           ksaregistrationstatusgso
                           ksaregistrationstatussfda
                           qatarqosregistrationstatus
                           lastchangedby
                           lastchangedat )
          WITH lt_update
        MAPPED DATA(lt_mapped)
        FAILED DATA(lt_failed)
        REPORTED DATA(lt_reported).

      " New success criterion: if no failed entries, mark each validated row as updated
      IF lt_failed-prodreg IS INITIAL.
        LOOP AT result ASSIGNING FIELD-SYMBOL(<fs_raw_res>).
          FIELD-SYMBOLS: <fs_param>   TYPE any,
                         <lv_status>  TYPE any,
                         <lv_message> TYPE any.
          ASSIGN COMPONENT '%param' OF STRUCTURE <fs_raw_res> TO <fs_param>.
          IF <fs_param> IS ASSIGNED.
            ASSIGN COMPONENT 'status' OF STRUCTURE <fs_param> TO <lv_status>.
            ASSIGN COMPONENT 'message' OF STRUCTURE <fs_param> TO <lv_message>.
            IF <lv_status> IS ASSIGNED AND <lv_message> IS ASSIGNED AND <lv_status> = 'S' AND <lv_message> = 'Validated successfully'.
              <lv_message> = 'Updated successfully'.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ELSE.
        LOOP AT lt_failed-prodreg INTO DATA(ls_failed).
          APPEND VALUE #( %cid               = ls_action_key-%cid
                          %param-row_number  = 0
                          %param-material    = ls_failed-%key-material
                          %param-status      = 'E'
                          %param-message_type = 'E'
                          %param-message     = 'Update failed'
                          %param-field_name  = 'DATABASE' ) TO result.
        ENDLOOP.
      ENDIF.

    ELSE.
      " Test run - just validate without saving
      " APPEND VALUE #( %cid             = ls_action_key-%cid
      "                 %param-row_number = 0
      "                 %param-status    = 'W'
      "                 %param-message_type = 'W'
      "                 %param-message   = |Test mode: { lv_success_count } records validated, { lv_error_count } errors (not saved)|
      "                 %param-field_name = '' ) TO result.
    ENDIF.

  ENDMETHOD.

  METHOD downloadtemplate.
    READ TABLE keys INDEX 1 INTO DATA(ls_action_key_dnld).

    DATA: lt_prod_reg   TYPE TABLE OF zprodreg,
          lt_excel_data TYPE TABLE OF z_a_ptp_prodreg_excel,
          ls_excel_data TYPE z_a_ptp_prodreg_excel,
          lv_where      TYPE string,
          lt_where      TYPE TABLE OF string,
          lv_timestamp  TYPE string,
          lv_filename   TYPE string,
          lv_xstring    TYPE xstring,
          ls_result     TYPE z_a_ptp_prodreg_dnld_rslt.

    " " Generate timestamp for filename (format: YYYYMMDD_HHMMSS)
    " DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
    " DATA(lv_time) = cl_abap_context_info=>get_system_time( ).
    " lv_timestamp = |{ lv_date DATE = USER }{ lv_time TIME = USER }|.
    " REPLACE ALL OCCURRENCES OF '-' IN lv_timestamp WITH ''.
    " REPLACE ALL OCCURRENCES OF ':' IN lv_timestamp WITH ''.
    " CONDENSE lv_timestamp NO-GAPS.

    " " FSD requirement: PRODREG_Upload_Datetimestamp.xls
    " lv_filename = |Product_Registration_Status.xlsx|.

    lv_filename = |Product_Registration_Status.xlsx|.

    " Build dynamic WHERE clause based on selection parameters
    LOOP AT keys INTO DATA(key).
      CLEAR lt_where.

      " Material filter
      IF key-%param-material IS NOT INITIAL.
        APPEND |material = '{ key-%param-material }'| TO lt_where.
      ENDIF.

      " Kuwait MOH status filter
      IF key-%param-kuwait_moh_status IS NOT INITIAL.
        APPEND |mmsta_kwt_moh = '{ key-%param-kuwait_moh_status }'| TO lt_where.
      ENDIF.

      " Bahrain MOH status filter
      IF key-%param-bahrain_moh_status IS NOT INITIAL.
        APPEND |mmsta_bhr_moh = '{ key-%param-bahrain_moh_status }'| TO lt_where.
      ENDIF.

      " Oman MQC status filter
      IF key-%param-oman_mqc_status IS NOT INITIAL.
        APPEND |mmsta_omn_mqc = '{ key-%param-oman_mqc_status }'| TO lt_where.
      ENDIF.

      " UAE DM status filter
      IF key-%param-uae_dm_status IS NOT INITIAL.
        APPEND |mmsta_uae_dm = '{ key-%param-uae_dm_status }'| TO lt_where.
      ENDIF.

      " KSA SABER status filter
      IF key-%param-ksa_saber_status IS NOT INITIAL.
        APPEND |mmsta_ksa_saber = '{ key-%param-ksa_saber_status }'| TO lt_where.
      ENDIF.

      " Qatar QOS status filter
      IF key-%param-qatar_qos_status IS NOT INITIAL.
        APPEND |mmsta_qa_qos = '{ key-%param-qatar_qos_status }'| TO lt_where.
      ENDIF.

      " Query existing data if filters provided - COMMENTED OUT FOR EMPTY TEMPLATE
*      IF lt_where IS NOT INITIAL.
*        CONCATENATE LINES OF lt_where INTO lv_where SEPARATED BY ' AND '.
*
*        " Select data from database based on filters
*        SELECT *
*          FROM zprodreg
*          WHERE (lv_where)
*          INTO TABLE @lt_prod_reg.
*
*        " Map to Excel structure
*        LOOP AT lt_prod_reg INTO DATA(ls_prod_reg).
*          CLEAR ls_excel_data.
*          ls_excel_data-material    = |{ ls_prod_reg-material ALPHA = OUT }|.  " Remove leading zeros
*          ls_excel_data-kuwait_moh  = ls_prod_reg-mmsta_kwt_moh.
*          ls_excel_data-bahrain_moh = ls_prod_reg-mmsta_bhr_moh.
*          ls_excel_data-oman_mqc    = ls_prod_reg-mmsta_omn_mqc.
*          ls_excel_data-uae_dm      = ls_prod_reg-mmsta_uae_dm.
*          ls_excel_data-ksa_saber   = ls_prod_reg-mmsta_ksa_saber.
*          ls_excel_data-qatar_qos   = ls_prod_reg-mmsta_qa_qos.
*          APPEND ls_excel_data TO lt_excel_data.
*        ENDLOOP.
*      ENDIF.

    ENDLOOP.

    TRY.
        DATA: lt_headers TYPE zcl_ca_excel_generator=>tt_column_headers,
              ls_excel   TYPE zcl_ca_excel_generator=>ty_excel_result.

        " Define FSD-compliant column headers
        APPEND VALUE #( column = 1  header = 'Material Number' ) TO lt_headers.
        APPEND VALUE #( column = 2  header = 'Kuwait MOH Status' ) TO lt_headers.
        APPEND VALUE #( column = 3  header = 'Kuwait PAI Status' ) TO lt_headers.
        APPEND VALUE #( column = 4  header = 'Bahrain MOH Status' ) TO lt_headers.
        APPEND VALUE #( column = 5  header = 'Oman MQC Status' ) TO lt_headers.
        APPEND VALUE #( column = 6  header = 'UAE DM Status' ) TO lt_headers.
        APPEND VALUE #( column = 7  header = 'UAE MOIAT Status' ) TO lt_headers.
        APPEND VALUE #( column = 8  header = 'KSA SABER Status' ) TO lt_headers.
        APPEND VALUE #( column = 9  header = 'KSA GSO Status' ) TO lt_headers.
        APPEND VALUE #( column = 10 header = 'KSA SFDA Status' ) TO lt_headers.
        APPEND VALUE #( column = 11 header = 'Qatar QOS Status' ) TO lt_headers.

        " Generate Excel using Tier 2 wrapper class
        ls_excel = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_excel_data
          it_headers    = lt_headers
          iv_sheet_name = 'Product Registration' ).

        " Return result
        APPEND VALUE #(
          %cid              = ls_action_key_dnld-%cid
          %param-filename    = ls_excel-filename
          %param-filecontent = ls_excel-filecontent
          %param-mimetype    = ls_excel-mimetype
          %param-filesize    = ls_excel-filesize
        ) TO result.

      CATCH cx_root INTO DATA(lx_error).
        " Error handling - return error in result
        APPEND VALUE #(
          %cid            = ls_action_key_dnld-%cid
          %param-filename = |Error: { lx_error->get_text( ) }|
          %param-filesize = 0
        ) TO result.
    ENDTRY.

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

ENDCLASS.
