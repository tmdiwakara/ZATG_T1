CLASS lsc_z_r_mdm_stockown_matnr DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PUBLIC SECTION.
    "Types
    TYPES: BEGIN OF ty_mdm_mara_uda,
             matnr                 TYPE matnr,
             zvarmatnr             TYPE matnr,
             vkorg                 TYPE vkorg,
             vtweg                 TYPE vtweg,
             werks                 TYPE werks_d,
             zudaid                TYPE zuda_id,
             zuda_valueid          TYPE zuda_id,
             zuda_id_text          TYPE zuda_idtext,
             created_by            TYPE syuname,
             created_at            TYPE timestampl,
             last_changed_by       TYPE syuname,
             last_changed_at       TYPE timestampl,
             local_last_changed_at TYPE timestampl,
             stockown_typ          TYPE zmda_stockown-zz1_stown_plt,
           END OF ty_mdm_mara_uda.
    TYPES: ltty_mara_uda TYPE TABLE OF ty_mdm_mara_uda.

    CLASS-DATA: gt_final_result  TYPE TABLE OF ty_mdm_mara_uda.
    CLASS-DATA: gt_processed_data TYPE zmdm_mara_uda__t.


ENDCLASS.

CLASS lsc_z_r_mdm_stockown_matnr IMPLEMENTATION.

ENDCLASS.

CLASS lhc_Z_R_MDM_STOCKOWN_MATNR DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF lty_excel_data,
             Material  TYPE matnr,
             ValidFrom TYPE char10,
           END OF lty_excel_data.
    TYPES: ltt_excel_data TYPE TABLE OF lty_excel_data.

    TYPES: BEGIN OF lty_excel_datatmp,
             Material  TYPE matnr,
             ValidFrom TYPE datum,
           END OF lty_excel_datatmp.
    TYPES: ltt_excel_datatmp TYPE TABLE OF lty_excel_datatmp.

    TYPES: BEGIN OF lty_error_data,
             line_no   TYPE i,
             Material  TYPE string,
             ValidFrom TYPE string,
           END OF lty_error_data.
    TYPES: ltt_error_data TYPE TABLE OF lty_error_data,
           lst_error_data TYPE lty_error_data.

    TYPES: BEGIN OF ty_column_header,
             column TYPE i,
             header TYPE string,
           END OF ty_column_header,
           ltt_column_headers TYPE STANDARD TABLE OF ty_column_header WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_excel_result,
             filename    TYPE string,
             filecontent TYPE xstring,
             mimetype    TYPE string,
             filesize    TYPE i,
           END OF ty_excel_result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_mdm_stockown_matnr RESULT result.

    METHODS LoadExcelContent FOR MODIFY
      IMPORTING keys   FOR ACTION z_r_mdm_stockown_matnr~LoadExcelContent
      RESULT    result.

    METHODS: validate_Excel
      IMPORTING it_excel TYPE ltt_excel_data
      EXPORTING et_error TYPE ltt_error_data
                et_valid TYPE ltt_excel_data.

    METHODS: process_data
      IMPORTING it_excel  TYPE ltt_excel_data
      EXPORTING et_status TYPE ZMDM_MARC_RETURN_t.

ENDCLASS.

CLASS lhc_Z_R_MDM_STOCKOWN_MATNR IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD LoadExcelContent.
    DATA: lt_reported     TYPE RESPONSE FOR REPORTED z_r_mdm_stockown_matnr,
          lt_failed       TYPE RESPONSE FOR FAILED z_r_mdm_stockown_matnr,
          lt_excel_data   TYPE TABLE OF z_r_mdm_stockown_matnr,
          lt_excel_reci   TYPE TABLE OF z_r_mdm_stockown_matnr,
          lt_error        TYPE ltt_error_data,
          lt_headers      TYPE ltt_column_headers,
          ls_excel_result TYPE ty_excel_result,
          lt_excel_im     TYPE ltt_excel_data,
          lt_status       TYPE ZMDM_MARC_RETURN_t.

    DATA: lv_filename  TYPE string,
          lv_timestamp TYPE string.

    " Extract excel data
    zcl_ca_extract_excel_data=>readexceldata(
      EXPORTING
        iv_ricef_id   = keys[ 1 ]-%param-ricef_id
        iv_file_id    = keys[ 1 ]-%param-file_id
        iv_table_type = 'Z_R_MDM_STOCKOWN_MATNR'
        IMPORTING
        er_excel_data = DATA(lv_data)
        es_excel_info = DATA(ls_excelinfo)
    ).

    " Validate file content structure
    IF lv_data IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = 'No data found in uploaded file. Please check file format and content.' ) )
      TO lt_reported-z_r_mdm_stockown_matnr.
      RETURN.
    ENDIF.

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lv_data->* TO <lf_t_temp_data>.
    lt_excel_data = CORRESPONDING #( <lf_t_temp_data> ).

    MOVE-CORRESPONDING lt_excel_data TO lt_excel_im.

    READ TABLE keys INTO DATA(key) INDEX 1.
    IF sy-subrc = 0.
    ENDIF.

    IF lt_excel_im IS NOT INITIAL.
      CALL METHOD validate_excel
        EXPORTING
          it_excel = lt_excel_im
        IMPORTING
          et_error = DATA(lt_error_data)
          et_valid = DATA(lt_valid_data).
    ELSE.
      APPEND VALUE #( %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text = 'No data found in uploaded file. Please check file format and content.' ) )
        TO lt_reported-z_r_mdm_stockown_matnr.
      RETURN.
    ENDIF.

    IF lt_error_data IS NOT INITIAL.
      " Errors found, generate error Excel

      lv_timestamp = |{ cl_abap_context_info=>get_system_date( ) DATE = USER }{ cl_abap_context_info=>get_system_time( ) TIME = USER }|.
      REPLACE ALL OCCURRENCES OF '-' IN lv_timestamp WITH ''.
      REPLACE ALL OCCURRENCES OF ':' IN lv_timestamp WITH ''.
      lv_filename = |Error_Information_{ lv_timestamp }.xlsx|.

      " Define column headers matching FSD template order (8 columns total)
      lt_headers = VALUE #(
        ( column = 1 header = 'Line Id')
        ( column = 2 header = 'Material' )
        ( column = 3 header = 'Description' )
      ).

      " Create Excel using custom generator
      ls_excel_result = zcl_ca_excel_generator=>create_excel_from_table(
        iv_filename   = lv_filename
        it_data       = lt_error_data
        it_headers    = lt_headers
        iv_sheet_name = 'Error Information'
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

      APPEND VALUE #( %msg = new_message_with_text(
         severity = if_abap_behv_message=>severity-error
         text = 'Error Occured, Please check log file for more details.' ) )
       TO lt_reported-z_r_mdm_stockown_matnr.
      RETURN.

      RETURN.
    ELSE.

      "Date conversion from DD.MM.YYYY to YYYYMMDD
      LOOP AT lt_valid_data ASSIGNING FIELD-SYMBOL(<lf_valid_data>).
        DATA(lv_validtodate) = <lf_valid_data>-validfrom.
        IF lv_validtodate IS NOT INITIAL.
          DATA(lv_day) = lv_validtodate+0(2).
          DATA(lv_month) = lv_validtodate+3(2).
          DATA(lv_year) = lv_validtodate+6(4).

          DATA(lv_sap_date) = |{ lv_year }{ lv_month }{ lv_day }|.
          <lf_valid_data>-validfrom = lv_sap_date.
        ENDIF.
      ENDLOOP.
      UNASSIGN <lf_valid_data>.


      CALL METHOD process_data
        EXPORTING
          it_excel  = lt_valid_data
        IMPORTING
          et_status = lt_status.

      IF lt_status IS NOT INITIAL.
        lv_timestamp = |{ cl_abap_context_info=>get_system_date( ) DATE = USER }{ cl_abap_context_info=>get_system_time( ) TIME = USER }|.
        REPLACE ALL OCCURRENCES OF '-' IN lv_timestamp WITH ''.
        REPLACE ALL OCCURRENCES OF ':' IN lv_timestamp WITH ''.
        lv_filename = |Material_Plant_Level_Update_Log_{ lv_timestamp }.xlsx|.

        " Define column headers matching FSD template order (8 columns total)
        lt_headers = VALUE #(
          ( column = 1 header = 'Status')

        ).

        " Create Excel using custom generator
        ls_excel_result = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_status
          it_headers    = lt_headers
          iv_sheet_name = 'Log Information'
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

        RETURN.
      ENDIF.

    ENDIF.


  ENDMETHOD.

  METHOD validate_excel.
    DATA: lt_import_data TYPE ltt_excel_data,
          lt_error       TYPE ltt_error_data,
          ls_error       TYPE lst_error_data.

    DATA: lv_matnr TYPE char18.

    "Assign input data to local table
    lt_import_data = it_excel.

    LOOP AT lt_import_data ASSIGNING FIELD-SYMBOL(<ls_excel>).
      lv_matnr = |{ <ls_excel>-material ALPHA = IN }|.
      <ls_excel>-material = lv_matnr.
    ENDLOOP.
    UNASSIGN <ls_excel>.

    "validate material
    SELECT product, ProductType, ProductCategory
    FROM i_product
    FOR ALL ENTRIES IN @lt_import_data
    WHERE product = @lt_import_data-material
    INTO TABLE @DATA(lt_material).

    " Validate and add relevant id's each row and collect errors
    LOOP AT lt_import_data ASSIGNING FIELD-SYMBOL(<lf_import_valid>).
      DATA(lv_tabix) = sy-tabix.
      CLEAR: ls_error.

      "Add line number & current workarea to error structure
*      MOVE-CORRESPONDING <lf_import_valid> TO ls_error.
*      ls_error-line_no = lv_tabix.

      " Validate Hierarchy Level 6 Description
      READ TABLE lt_material INTO DATA(ls_material) WITH KEY product = <lf_import_valid>-material.
      IF sy-subrc = 0.
        IF ls_material-ProductType = 'ZAWA' AND ( ls_material-ProductCategory = '01' OR ls_material-ProductCategory = '02' ).
          "valid
        ELSE.
          IF ls_error-line_no IS NOT INITIAL.
          ELSE.
            ls_error-line_no = lv_tabix.
          ENDIF.
          ls_error-material = <lf_import_valid>-material.
          ls_error-validfrom = |Please check Material Type for { <lf_import_valid>-material }.| .
        ENDIF.
      ELSE.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-material = <lf_import_valid>-material.
        ls_error-validfrom = |Please check Material Type for { <lf_import_valid>-material }.| .
      ENDIF.

      IF ls_error-line_no IS NOT INITIAL.
        APPEND ls_error TO lt_error.
      ENDIF.
    ENDLOOP.

    "return error table
    et_error = lt_error.

    "return valid data table"
    et_valid = lt_import_data.

  ENDMETHOD.

  METHOD process_data.

    "Ranges
    DATA: lr_salesorg TYPE RANGE OF vkorg,
          lr_distchan TYPE RANGE OF vtweg,
          lr_matnr    TYPE RANGE OF matnr,
          lr_udaid    TYPE RANGE OF z_i_mda_uda_id_details-UdaId.

    "Local
    DATA: lv_udaid TYPE zuda_id.

    DATA: lt_status TYPE ZMDM_MARC_RETURN_t.

    "Types
    TYPES: BEGIN OF ty_mdm_mara_uda,
             matnr                 TYPE matnr,
             zvarmat               TYPE matnr,
             vkorg                 TYPE vkorg,
             vtweg                 TYPE vtweg,
             werks                 TYPE werks_d,
             zudaid                TYPE zuda_id,
             zuda_valueid          TYPE zuda_id,
             zuda_id_text          TYPE zuda_idtext,
             created_by            TYPE syuname,
             created_at            TYPE timestampl,
             last_changed_by       TYPE syuname,
             last_changed_at       TYPE timestampl,
             local_last_changed_at TYPE timestampl,
             stockown_typ          TYPE zmda_stockown-zz1_stown_plt,
           END OF ty_mdm_mara_uda.
    TYPES: ltty_mara_uda TYPE TABLE OF ty_mdm_mara_uda.
    DATA: lst_mdm_mara_uda TYPE ty_mdm_mara_uda,
          ltt_mdm_mara_uda TYPE TABLE OF ty_mdm_mara_uda,
          lt_final_result  TYPE TABLE OF ty_mdm_mara_uda,
          lt_excel_datatmp TYPE ltt_excel_datatmp.

    DATA: lt_processed_data TYPE zmdm_mara_uda__t.

    "Assign import parameter to local table with date conversion
    lt_excel_datatmp = CORRESPONDING #( it_excel  MAPPING validfrom = validfrom ).

    "--------------------------------------------------------------------------------------
    "-------------------------------------General Selection--------------------------------
    "--------------------------------------------------------------------------------------

*    "Get staging table data
*    SELECT *
*      FROM z_i_mdm_stockown
*      INTO TABLE @DATA(lt_staging_data).
*
*    " Fetch stock ownership data with brand details (remove later)
*    SELECT *
*      FROM i_product
*      FOR ALL ENTRIES IN @lt_staging_data
*      WHERE Brand = @lt_staging_data-BrandID
*      INTO TABLE @DATA(lt_stockown_mara).

    "Get Staging / MARA / MARC data - Join CDS
    SELECT *
      FROM z_i_mdm_stockown_mara
      FOR ALL ENTRIES IN @lt_excel_datatmp
      WHERE product = @lt_excel_datatmp-material AND
            validfrom = @lt_excel_datatmp-validfrom
      INTO TABLE @DATA(lt_stockown_maratmp).

    SORT lt_stockown_maratmp BY product CrossPlantConfigurableProduct werks.
    DELETE ADJACENT DUPLICATES FROM lt_stockown_maratmp
    COMPARING product CrossPlantConfigurableProduct werks vkorg vtweg.
*      COMPARING product CrossPlantConfigurableProduct werks.

    " Get current timestamp
    GET TIME STAMP FIELD DATA(lv_timestamp).

    "--------------------------------------------------------------------------------------
    "-------------------------------------Cluster Mapping----------------------------------
    "--------------------------------------------------------------------------------------

    "Get cluster details for UDA ID fetch
    SELECT ricefid, PropName1, PropertyDesc2
        FROM z_i_mdm_stockown_cluster
        WHERE RicefID = 'MDA-E-E0030'
          AND PropName1 = 'ZCLUSTER'
        INTO TABLE @DATA(lt_cluster_param).

    "Add leading zeros to UDA ID
    LOOP AT lt_cluster_param ASSIGNING FIELD-SYMBOL(<lf_cluster_param>).
      <lf_cluster_param>-PropertyDesc2 = |{ <lf_cluster_param>-PropertyDesc2 ALPHA = IN }|.
      lv_udaid = <lf_cluster_param>-PropertyDesc2.
    ENDLOOP.

    "cluster data - fetch data from 'zmdm_udaid'
    SELECT *
    FROM z_i_mda_uda_id_details
    FOR ALL ENTRIES IN @lt_cluster_param
    WHERE UdaId  = @lt_cluster_param-PropertyDesc2
    INTO TABLE @DATA(lt_udaid_data).

    " Fetch Sales organization data - cluster wise
    SELECT *
      FROM z_i_mdm_stockown_cluster
      FOR ALL ENTRIES IN @lt_udaid_data
      WHERE RicefID = 'MDA-E-E0008' AND
            ActionCode = 'VALIDATION_SALES_ORG' AND
            PropertyVal2 = @lt_udaid_data-UdaClassification
      INTO TABLE @DATA(lt_cluster_salesorg).

    " Fetch Distribution channel data - cluster wise
    SELECT *
      FROM z_i_mdm_stockown_cluster
      FOR ALL ENTRIES IN @lt_udaid_data
      WHERE RicefID = 'MDA-E-E0008' AND
            ActionCode = 'VALIDATION_DISTRIBUT' AND
            PropertyVal2 = @lt_udaid_data-UdaClassification
      INTO TABLE @DATA(lt_cluster_distchanel).

    " Create Cartesian product without nested loops
    ltt_mdm_mara_uda = VALUE #( FOR ls_salesorg IN lt_cluster_salesorg
                               FOR ls_distchan IN lt_cluster_distchanel
                               ( vkorg = ls_salesorg-PropertyVal1
                                 vtweg = ls_distchan-PropertyVal1 ) ).

    " Create all combinations without nested loops
*   lt_final_result
*    lt_processed_data = VALUE #( FOR ls_mdm IN ltt_mdm_mara_uda
*                               FOR ls_maratmp IN lt_stockown_maratmp
*                               ( vkorg                   = ls_mdm-vkorg
*                                 vtweg                   = ls_mdm-vtweg
*                                 matnr                   = ls_maratmp-CrossPlantConfigurableProduct
*                                 zvarmat                 = ls_maratmp-product
*                                 werks                   = ls_maratmp-werks
*                                 zudaid                  = lv_udaid
*                                 zuda_id_text            = ls_maratmp-ClusterMapping
*                                 created_by              = sy-uname
*                                 created_at              = lv_timestamp
**                                last_changed_by         = sy-uname
**                                last_changed_at         = lv_timestamp
**                                local_last_changed_at   = lv_timestamp
*                                 stockown_typ            = ls_maratmp-StockOwnershipType ) ).

    lt_processed_data = VALUE #( FOR ls_maratmp IN lt_stockown_maratmp
                                   ( vkorg                   = ls_maratmp-vkorg
                                     vtweg                   = ls_maratmp-vtweg
                                     matnr                   = ls_maratmp-CrossPlantConfigurableProduct
                                     zvarmat                 = ls_maratmp-product
                                     werks                   = ls_maratmp-werks
                                     zudaid                  = lv_udaid
                                     zuda_id_text            = ls_maratmp-ClusterMapping
                                     created_by              = sy-uname
                                     created_at              = lv_timestamp
*                                last_changed_by         = sy-uname
*                                last_changed_at         = lv_timestamp
*                                local_last_changed_at   = lv_timestamp
                                     stockown_typ            = ls_maratmp-StockOwnershipType ) ).

    "pass data to save
*    lsc_z_r_mdm_stockown_matnr=>gt_final_result = lt_final_result.
    lsc_z_r_mdm_stockown_matnr=>gt_processed_data = lt_processed_data.

    "--------------------------------------------------------------------------------------
    "--------------------------------------Floor Mapping-----------------------------------
    "--------------------------------------------------------------------------------------

    "Get floor details for UDA ID fetch
    SELECT ricefid, PropName1, PropertyDesc2
        FROM z_i_mdm_stockown_cluster
        WHERE RicefID = 'MDA-E-E0030'
          AND PropName1 = 'ZFLOORMAP'
        INTO TABLE @DATA(lt_floor_param).

    "Add leading zeros to UDA ID
    LOOP AT lt_floor_param ASSIGNING FIELD-SYMBOL(<lf_floor_param>).
      <lf_floor_param>-PropertyDesc2 = |{ <lf_floor_param>-PropertyDesc2 ALPHA = IN }|.
      CLEAR lv_udaid.
      lv_udaid = <lf_floor_param>-PropertyDesc2.
    ENDLOOP.

    "floor data - fetch data from 'zmdm_udaid'
    SELECT *
    FROM z_i_mda_uda_id_details
    FOR ALL ENTRIES IN @lt_floor_param
    WHERE UdaId  = @lt_floor_param-PropertyDesc2
    INTO TABLE @DATA(lt_udaid_floor).

    " Fetch Sales organization data - floor wise
    SELECT *
      FROM z_i_mdm_stockown_cluster
      FOR ALL ENTRIES IN @lt_udaid_floor
      WHERE RicefID = 'MDA-E-E0008' AND
            ActionCode = 'VALIDATION_SALES_ORG' AND
            PropertyVal2 = @lt_udaid_floor-UdaClassification
      INTO TABLE @DATA(lt_floor_salesorg).

    " Fetch Distribution channel data - floor wise
    SELECT *
      FROM z_i_mdm_stockown_cluster
      FOR ALL ENTRIES IN @lt_udaid_floor
      WHERE RicefID = 'MDA-E-E0008' AND
            ActionCode = 'VALIDATION_DISTRIBUT' AND
            PropertyVal2 = @lt_udaid_floor-UdaClassification
      INTO TABLE @DATA(lt_floor_distchanel).

    CLEAR: lt_final_result, ltt_mdm_mara_uda.

    " Create Cartesian product without nested loops
    ltt_mdm_mara_uda = VALUE #( FOR ls_salesorg IN lt_cluster_salesorg
                               FOR ls_distchan IN lt_cluster_distchanel
                               ( vkorg = ls_salesorg-PropertyVal1
                                 vtweg = ls_distchan-PropertyVal1 ) ).

    " Create all combinations without nested loops
*    lt_final_result
*    lt_processed_data = VALUE #( FOR ls_mdm IN ltt_mdm_mara_uda
*                              FOR ls_maratmp IN lt_stockown_maratmp
*                              ( vkorg                   = ls_mdm-vkorg
*                                vtweg                   = ls_mdm-vtweg
*                                matnr                   = ls_maratmp-CrossPlantConfigurableProduct
*                                zvarmat               = ls_maratmp-product
*                                werks                   = ls_maratmp-werks
*                                zudaid                  = lv_udaid
*                                zuda_id_text            = ls_maratmp-FloorMapping
*                                created_by              = sy-uname
*                                created_at              = lv_timestamp
**                                last_changed_by         = sy-uname
**                                last_changed_at         = lv_timestamp
**                                local_last_changed_at   = lv_timestamp
*                                stockown_typ            = ls_maratmp-StockOwnershipType ) ).

    lt_processed_data = VALUE #( FOR ls_maratmp IN lt_stockown_maratmp
                                   ( vkorg           = ls_maratmp-vkorg
                                     vtweg           = ls_maratmp-vtweg
                                     matnr           = ls_maratmp-CrossPlantConfigurableProduct
                                     zvarmat         = ls_maratmp-product
                                     werks           = ls_maratmp-werks
                                     zudaid          = lv_udaid
                                     zuda_id_text    = ls_maratmp-FloorMapping
                                     created_by      = sy-uname
                                     created_at      = lv_timestamp
*                                last_changed_by         = sy-uname
*                                last_changed_at         = lv_timestamp
*                                local_last_changed_at   = lv_timestamp
                                     stockown_typ    = ls_maratmp-StockOwnershipType ) ).

    "pass data to save
*    APPEND LINES OF lt_final_result TO lsc_z_r_mdm_stockown_matnr=>gt_final_result.
    APPEND LINES OF lt_processed_data TO lsc_z_r_mdm_stockown_matnr=>gt_processed_data.

    "--------------------------------------------------------------------------------------
    "---------------------------------------Update MARC------------------------------------
    "--------------------------------------------------------------------------------------

    DATA: it_pass TYPE zmdm_mara_uda__t,
          lt_fail TYPE zmdm_mara_uda__t.

    DATA: lv_filename     TYPE string,
          lv_timestamp1   TYPE string,
          lt_headers      TYPE ltt_column_headers,
          ls_excel_result TYPE ty_excel_result.

    DATA(lt_pass_data) = lsc_z_r_mdm_stockown_matnr=>gt_processed_data. ""gt_final_result.
    DATA lo_save_data TYPE REF TO zcl_mdm_update_zmara_uda.

    CREATE OBJECT lo_save_data.

    IF lo_save_data IS BOUND.
*      lo_save_data->save_table( it_data = lt_pass_data ).
      lo_save_data->process_save(
        EXPORTING
          it_data = lt_pass_data
        IMPORTING
          et_pass = it_pass
          et_fail = lt_fail
          et_status = lt_status
      ).
    ENDIF.

    et_status = lt_status.


**    " Update MARC data
**    CALL FUNCTION 'ZFM_UPDATE_MARC'
**      EXPORTING
**        it_staging = lt_mdm_stockown_data
**        it_marc    = lt_mdm_stockown_marc_data.

  ENDMETHOD.

ENDCLASS.
