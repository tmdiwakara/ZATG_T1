*---------------------------------------------------------------------*
* Interface - Store Operations - JARD third party inventory snapshot
*           integration outbound
*---------------------------------------------------------------------*
* Title        :  Class for AL11 file upload via an Application Job
* Item Ref     :  SO-OB-I0001
* Date         :  03/05/2025
* Author       :  Basavaraj MM / TM6377
*---------------------------------------------------------------------*
* M O D I F I C A T I O N   L O G
*---------------------------------------------------------------------*
* Date         Programmer    Request #    Description
*---------------------------------------------------------------------*
* 03/05/2025   TM6377        DS4K901110   DEV: SO-OB-I0001 Inventory Snapshot R2
*---------------------------------------------------------------------*
CLASS zcl_ret_phyinv_snpsht_job_exe DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES: BEGIN OF gty_params,
             matnr_range TYPE RANGE OF matnr,
             werks_range TYPE RANGE OF werks_d,
             lgort_range TYPE RANGE OF lgort_d,
             mtart_range TYPE RANGE OF mtart,
             matkl_range TYPE RANGE OF matkl,
             lgpbe_range TYPE RANGE OF lgpbe,
             plctdt      TYPE d,
             pirefdt     TYPE xblnr1,
           END OF gty_params.

    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.

    CLASS-DATA go_log TYPE REF TO if_bali_log.

    CLASS-METHODS:
      execute_job
        IMPORTING is_params TYPE gty_params
        EXPORTING ev_result TYPE string,

      add_text_to_log
        IMPORTING
         iv_text TYPE string
          iv_severity TYPE if_bali_constants=>ty_severity
            DEFAULT if_bali_constants=>c_severity_status.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.


CLASS zcl_ret_phyinv_snpsht_job_exe IMPLEMENTATION.

  METHOD if_apj_dt_exec_object~get_parameters.
    "------------------------------------------------------------
    " Parameter Definition for Job Template
    "------------------------------------------------------------
    et_parameter_def = VALUE #(
      ( selname = 'P_MATNR'  kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 40 param_text = 'Materials' )
      ( selname = 'P_WERKS'  kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 4  mandatory_ind = abap_true  param_text = 'Plants' )
      ( selname = 'P_LGORT'  kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 4  param_text = 'Storage Locations' )
      ( selname = 'P_MGROUP' kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 9  param_text = 'Material Groups' )
      ( selname = 'P_MTYPES' kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 4  param_text = 'Material Types' )
      ( selname = 'P_STBINS' kind = if_apj_dt_exec_object=>select_option datatype = 'C' length = 10 param_text = 'Storage Bins' )
      ( selname = 'P_PLCTDT' kind = if_apj_dt_exec_object=>parameter     datatype = 'D' length = 8  mandatory_ind = abap_true  param_text = 'Planned Count Date' )
      ( selname = 'P_PIRFDT' kind = if_apj_dt_exec_object=>parameter     datatype = 'C' length = 16 mandatory_ind = abap_true  param_text = 'Physical Inventory Reference'
       )
    ).

    "------------------------------------------------------------
    " Default Values for Template (to avoid mandatory warnings)
    "------------------------------------------------------------
*    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).

    et_parameter_val = VALUE #(
      ( selname = 'P_WERKS'  kind = if_apj_dt_exec_object=>select_option sign = 'I' option = 'EQ' low = '3197' )
*      ( selname = 'P_PLCTDT' kind = if_apj_dt_exec_object=>parameter     low = lv_date )
*      ( selname = 'P_PIRFDT' kind = if_apj_dt_exec_object=>parameter     low = 'TEST_FREEZ_PID1' )
    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    DATA: ls_params TYPE gty_params,
          lv_result TYPE string.



    "------------------------------------------------------------
    " 1️⃣ Initialize Log
    "------------------------------------------------------------
    TRY.
        go_log = cl_bali_log=>create_with_header(
                   cl_bali_header_setter=>create(
                     object      = 'ZATG_EWM'
                     subobject   = 'IMG_UPLOAD'
                     external_id = |JOB_{ cl_abap_context_info=>get_system_date( ) }_{
                                       cl_abap_context_info=>get_system_time( ) }| ) ).
        add_text_to_log( |Application Job started via RAP.| ).
      CATCH cx_bali_runtime.
        RETURN. " no log -> no processing
    ENDTRY.

    "------------------------------------------------------------
    " 2️⃣ Parse Job Parameters
    "------------------------------------------------------------
    LOOP AT it_parameters INTO DATA(ls_param).
      CASE ls_param-selname.
        WHEN 'P_MATNR'.   APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_param-low ) TO ls_params-matnr_range.
        WHEN 'P_WERKS'.   APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_param-low ) TO ls_params-werks_range.
        WHEN 'P_LGORT'.   APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_param-low ) TO ls_params-lgort_range.
        WHEN 'P_MTYPES'.  APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_param-low ) TO ls_params-mtart_range.
        WHEN 'P_MGROUP'.  APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_param-low ) TO ls_params-matkl_range.
        WHEN 'P_STBINS'.  APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_param-low ) TO ls_params-lgpbe_range.
        WHEN 'P_PLCTDT'.  ls_params-plctdt = ls_param-low.
        WHEN 'P_PIRFDT'.  ls_params-pirefdt = ls_param-low.
      ENDCASE.
    ENDLOOP.

    add_text_to_log( |Parameters received successfully.| ).

    "------------------------------------------------------------
    " 3️⃣ Validate Mandatory Parameters
    "------------------------------------------------------------
    IF ls_params-werks_range IS INITIAL OR ls_params-plctdt IS INITIAL OR ls_params-pirefdt IS INITIAL.
      add_text_to_log(
        iv_text     = |Mandatory parameters missing (Plant/Ref/Date) — Job aborted.|
        iv_severity = if_bali_constants=>c_severity_error ).
      RETURN.
    ENDIF.

    add_text_to_log( |Parameter validation passed.| ).

    "------------------------------------------------------------
    " 4️⃣ Execute Core Business Logic
    "------------------------------------------------------------
    TRY.
        execute_job(
          EXPORTING is_params = ls_params
          IMPORTING ev_result = lv_result ).

        add_text_to_log(
          iv_text     = |Job completed successfully. { lv_result }|
          iv_severity = if_bali_constants=>c_severity_status ).

      CATCH cx_root INTO DATA(lx_err).
        add_text_to_log(
          iv_text     = |Job failed with error: { lx_err->get_text( ) }|
          iv_severity = if_bali_constants=>c_severity_error ).
    ENDTRY.
  ENDMETHOD.


  METHOD execute_job.
    add_text_to_log( |Data extraction started.| ).

        DATA(lv_ref_input) = is_params-pirefdt.
    DATA lv_ref_db    TYPE z_i_ret_physinvtoryinv_header-stock_count_id.

    " First, try to find the actual case version in DB (case-insensitive)
    SELECT SINGLE stock_count_id
      FROM z_i_ret_physinvtoryinv_header
      WHERE store_id IN @is_params-werks_range
*        AND storagelocation IN @is_params-lgort_range
        AND schedule_date EQ @is_params-plctdt
*        AND lower( stock_count_id ) = lower( @lv_ref_input )
      INTO @lv_ref_db.

    IF sy-subrc = 0.
      " Use the correctly cased reference value for subsequent selects
*      is_params-pirefdt = lv_ref_db.
    ENDIF.

    " Example: Fetch header data
    SELECT *
      FROM z_i_ret_physinvtoryinv_header
      WHERE store_id        IN @is_params-werks_range
        AND storagelocation IN @is_params-lgort_range
        AND schedule_date    EQ @is_params-plctdt
        AND stock_count_id   EQ @lv_ref_db
      INTO TABLE @DATA(lt_header).

    IF sy-subrc <> 0.
      add_text_to_log(
        iv_text     = |No data found for Plant={ is_params-werks_range[ 1 ]-low } Ref={ is_params-pirefdt }|
        iv_severity = if_bali_constants=>c_severity_warning ).
      ev_result = 'No data'.
      RETURN.
    ENDIF.

    add_text_to_log( |Header data fetched successfully.| ).

    " --- continue with your JSON + file write logic ---
    DATA: lv_timestamp    TYPE timestampl,
          lv_epoch        TYPE timestampl,
          lv_diff_sec     TYPE i,
          lv_unix_millis  TYPE string,
          lv_json         TYPE string,
          lv_json_item    TYPE string,
          lv_json_barcode TYPE string.

    " Define output structures (same as Batch mode)
    TYPES: BEGIN OF lty_header_file,
             stock_count_id            TYPE z_i_ret_physinvtoryinv_header-stock_count_id,
             store_id                  TYPE z_i_ret_physinvtoryinv_header-store_id,
             store_name                TYPE z_i_ret_physinvtoryinv_header-store_name,
             description               TYPE z_i_ret_physinvtoryinv_header-description,
             product_group_schedule_id TYPE z_i_ret_physinvtoryinv_header-product_group_schedule_id,
             schedule_date             TYPE z_i_ret_physinvtoryinv_header-schedule_date,
             type                      TYPE z_i_ret_physinvtoryinv_header-type,
             status                    TYPE z_i_ret_physinvtoryinv_header-status,
             start_time                TYPE z_i_ret_physinvtoryinv_header-start_time,
             update_date_time          TYPE z_i_ret_physinvtoryinv_header-update_date_time,
             total_item_count          TYPE z_i_ret_physinvtoryinv_header-total_item_count,
           END OF lty_header_file.
    DATA: lt_header_file TYPE TABLE OF lty_header_file.

    TYPES: BEGIN OF lty_item_file,
             id               TYPE i,
             store_id         TYPE z_i_ret_phyinv_count_details-store_id,
             stock_count_id   TYPE z_i_ret_phyinv_count_details-stock_id,
             item_id          TYPE z_i_ret_phyinv_count_details-item_id,
             item_description TYPE z_i_ret_phyinv_count_details-material_description,
             department_id    TYPE i,
             department_name  TYPE string,
             class_id         TYPE i,
             class_name       TYPE string,
             subclass_id      TYPE i,
             subclass_name    TYPE string,
             group_name       TYPE string,
             vpn              TYPE z_i_ret_phyinv_count_details-barcode,
             color            TYPE string,
             size             TYPE string,
             season           TYPE string,
             batch_code       TYPE z_i_ret_phyinv_count_details-batch,
           END OF lty_item_file.
    DATA: lt_item_file TYPE TABLE OF lty_item_file.

    TYPES: BEGIN OF lty_barcode_file,
             stock_count_id TYPE z_i_ret_physinvtoryinv_header-stock_count_id,
             item_id        TYPE z_i_ret_phyinv_count_details-material,
             barcode        TYPE z_i_ret_phyinv_count_details-barcode,
           END OF lty_barcode_file.
    DATA: lt_barcode TYPE TABLE OF lty_barcode_file.

    " Select data for header
    SELECT *
    FROM z_i_ret_physinvtoryinv_header
    WHERE store_id IN @is_params-werks_range
    AND storagelocation IN @is_params-lgort_range
    AND schedule_date EQ @is_params-plctdt
    AND stock_count_id EQ  @lv_ref_db ""@is_params-pirefdt
    INTO TABLE @lt_header.

    IF sy-subrc EQ 0.
      " select data for line items
      SELECT *
      FROM z_i_ret_phyinv_count_details
      FOR ALL ENTRIES IN @lt_header
      WHERE stock_id EQ @lt_header-phyinv_doc
      INTO TABLE @DATA(lt_item).

      IF sy-subrc EQ 0.
        " Prepare data for Item and barcode file transfer
        DATA(lv_counter) = 1.
        lt_item_file = VALUE #( FOR ls_item IN lt_item
        ( id = lv_counter
        store_id = ls_item-store_id
        stock_count_id = ls_item-stock_id
        item_id = ls_item-item_id
        item_description = ls_item-material_description
        department_id = ''
        department_name = ' '
        class_id = ''
        class_name = ' '
        subclass_id = ''
        subclass_name = ''
        group_name = ''
        vpn = ls_item-barcode
        color = ' '
        size = ''
        season = ''
        batch_code = ls_item-batch ) ).

        lt_barcode = VALUE #( FOR ls_items IN lt_item
        ( stock_count_id = ls_items-stock_id
        item_id = ls_items-item_id
        barcode = ls_items-barcode ) ).
      ENDIF.
      " Prepare data for Header file transfer
      lt_header_file = VALUE #( FOR ls_header IN lt_header
      ( stock_count_id = ls_header-stock_count_id
      store_id = ls_header-store_id
      store_name = ls_header-store_name
      description = ls_header-description
      product_group_schedule_id = ls_header-product_group_schedule_id
      schedule_date = ls_header-schedule_date
      type = ls_header-type
      status = ls_header-status
      start_time = ls_header-start_time
      update_date_time = ls_header-update_date_time
      total_item_count = ls_header-total_item_count ) ).
    ENDIF.

    " Generate timestamp
    GET TIME STAMP FIELD lv_timestamp.
    lv_epoch = '19700101000000'.
    lv_diff_sec = cl_abap_tstmp=>subtract( tstmp1 = lv_timestamp tstmp2 = lv_epoch ).
    lv_unix_millis = lv_diff_sec * 1000.
    REPLACE ALL OCCURRENCES OF '.' IN lv_unix_millis WITH ''.
    DATA(lv_timestp) = lv_unix_millis+0(14).

    " Process all three files
    DATA: lv_file              TYPE string,
          lv_file_path         TYPE string,
          lv_file_item         TYPE string,
          lv_file_path_item    TYPE string,
          lv_file_barcode      TYPE string,
          lv_file_path_barcode TYPE string.

    " Header file
    lv_file = |JARD_STOCK_COUNT_HEADER_{ lv_timestp }|.
    lv_file_path = lv_file. "2604
    CLEAR lv_json.
    LOOP AT lt_header_file INTO DATA(ls_header1).
      lv_json = lv_json && |\{| &&
      |"stock_count_id":"{ ls_header1-stock_count_id }",| &&
      |"store_id":"{ ls_header1-store_id }",| &&
      |"store_name":"{ ls_header1-store_name }",| &&
      |"description":"{ ls_header1-description }",| &&
      |"product_group_schedule_id":"{ ls_header1-product_group_schedule_id }",| &&
      |"schedule_date":"{ ls_header1-schedule_date }",| &&
      |"type":"{ ls_header1-type }",| &&
      |"status":{ ls_header1-status },| &&
      |"start_time":"{ ls_header1-start_time }",| &&
      |"update_date_time":"{ ls_header1-update_date_time }",| &&
      |"total_item_count":{ ls_header1-total_item_count }| &&
      |\}|.
      IF sy-tabix < lines( lt_header_file ).
        lv_json = lv_json && cl_abap_char_utilities=>newline.
      ENDIF.
    ENDLOOP.
    IF lv_file_path IS NOT INITIAL AND lv_json IS NOT INITIAL.
      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
      im_file_path = lv_file_path
      im_json_input = lv_json ).

    ENDIF.

    " Item file
    lv_file_item = |JARD_STOCK_COUNT_DETAILS_{ lv_timestp }|.
    lv_file_path_item = lv_file_item.
    CLEAR lv_json_item.
    LOOP AT lt_item_file INTO DATA(ls_item1).
      lv_json_item = lv_json_item && |\{| &&
      |"id":{ ls_item1-id },| &&
      |"store_id":"{ ls_item1-store_id }",| &&
      |"stock_count_id":"{ ls_item1-stock_count_id }",| &&
      |"item_id":"{ ls_item1-item_id }",| &&
      |"item_description":"{ ls_item1-item_description }",| &&
      |"department_id":{ ls_item1-department_id },| &&
      |"department_name":"{ ls_item1-department_name }",| &&
      |"class_id":{ ls_item1-class_id },| &&
      |"class_name":"{ ls_item1-class_name }",| &&
      |"subclass_id":{ ls_item1-subclass_id },| &&
      |"subclass_name":"{ ls_item1-subclass_name }",| &&
      |"group_name":"{ ls_item1-group_name }",| &&
      |"vpn":"{ ls_item1-vpn }",| &&
      |"color":"{ ls_item1-color }",| &&
      |"size":"{ ls_item1-size }",| &&
      |"season":"{ ls_item1-season }",| &&
      |"batch_code":"{ ls_item1-batch_code }"| &&
      |\}|.
      IF sy-tabix < lines( lt_item_file ).
        lv_json_item = lv_json_item && cl_abap_char_utilities=>newline.
      ENDIF.
    ENDLOOP.
    " call the class to write date to file server
    IF lv_file_path_item IS NOT INITIAL AND lv_json_item IS NOT INITIAL.
      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
      im_file_path = lv_file_path_item
      im_json_input = lv_json_item ).
    ENDIF.
    lv_file_barcode = |JARD_STOCK_COUNT_BARCODE_{ lv_timestp }|.
    lv_file_path_barcode = lv_file_barcode.
    CLEAR lv_json_barcode.
    LOOP AT lt_barcode INTO DATA(ls_barcode).
      lv_json_barcode = lv_json_barcode && |\{| &&
      |stock_count_id":"{ ls_barcode-stock_count_id }",| &&
      |"item_id":"{ ls_barcode-item_id }",| &&
      |"barcode":"{ ls_barcode-barcode }"| &&
      |\}|.
      IF sy-tabix < lines( lt_barcode ).
        lv_json_barcode = lv_json_barcode && cl_abap_char_utilities=>newline.
      ENDIF.
    ENDLOOP.
    IF lv_file_path_barcode IS NOT INITIAL AND lv_json_barcode IS NOT INITIAL.
      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
      im_file_path = lv_file_path_barcode
      im_json_input = lv_json_barcode ).
    ENDIF.
    " SOH
    TYPES: BEGIN OF lty_soh_file,
             store_id            TYPE werks_d,
             stock_count_id      TYPE char20,
             item_id             TYPE matnr,
             item_description    TYPE maktx,
             on_hand_qty         TYPE labst,
             uom                 TYPE meins,
             batch_code          TYPE charg_d,
             valuation_type      TYPE char10,
             storage_location    TYPE lgort_d,
             last_goods_movement TYPE budat,
             season              TYPE string,
           END OF lty_soh_file.

    DATA: lt_soh_file TYPE STANDARD TABLE OF lty_soh_file,
          ls_soh_file TYPE lty_soh_file.
    TYPES: BEGIN OF lty_sdata,
             werks TYPE werks_d,
             matnr TYPE matnr,
             labst TYPE labst,
             meins TYPE meins,
             charg TYPE charg_d,
             bwtar TYPE char10,
             budat TYPE budat,
           END OF lty_sdata.
    DATA lt_sdata_raw TYPE STANDARD TABLE OF lty_sdata.
    DATA lt_sdata_agg TYPE STANDARD TABLE OF lty_sdata.

    " Fetch stock quantities for same plant/materials
    SELECT FROM z_i_ret_stock_onhand
    FIELDS
    plant AS werks,
    product AS matnr,
    onhandqty AS labst,
    baseunit AS meins,
    batch AS charg,
    valuationtype AS bwtar,
    lastmovementdate AS budat
    WHERE plant IN @is_params-werks_range
    AND product IN @is_params-matnr_range
    INTO CORRESPONDING FIELDS OF TABLE @lt_sdata_raw.

    IF lt_sdata_raw IS NOT INITIAL.

      SORT lt_sdata_raw BY werks matnr budat DESCENDING.

      DATA lt_sdata_temp TYPE HASHED TABLE OF lty_sdata WITH UNIQUE KEY werks matnr.

      LOOP AT lt_sdata_raw INTO DATA(ls_row).
        READ TABLE lt_sdata_temp WITH TABLE KEY werks = ls_row-werks
        matnr = ls_row-matnr
        TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          READ TABLE lt_sdata_temp WITH TABLE KEY werks = ls_row-werks
          matnr = ls_row-matnr
          INTO DATA(ls_exist).
          ls_exist-labst = ls_exist-labst + ls_row-labst.
          MODIFY TABLE lt_sdata_temp FROM ls_exist.
        ELSE.
          INSERT ls_row INTO TABLE lt_sdata_temp.
        ENDIF.
      ENDLOOP.

      " Aggregate data into SOH file
      LOOP AT lt_sdata_temp INTO DATA(ls_sdata).
        CLEAR ls_soh_file.
        ls_soh_file-store_id = ls_sdata-werks.
        ls_soh_file-stock_count_id = is_params-pirefdt.
        ls_soh_file-item_id = ls_sdata-matnr.
        ls_soh_file-item_description = ''.
        ls_soh_file-on_hand_qty = ls_sdata-labst.
        ls_soh_file-uom = ls_sdata-meins.
        ls_soh_file-batch_code = ls_sdata-charg.
        ls_soh_file-valuation_type = ls_sdata-bwtar.
        ls_soh_file-storage_location = ''.
        ls_soh_file-last_goods_movement = ls_sdata-budat.
        ls_soh_file-season = ''.
        APPEND ls_soh_file TO lt_soh_file.
      ENDLOOP.

      " Serialize and write SOH file
      DATA(lv_json_soh) = /ui2/cl_json=>serialize(
      data = lt_soh_file
      pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).

      DATA(lv_file_soh) = |JARD_STOCK_COUNT_SOH_{ lv_timestp }|.

      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
      EXPORTING
      im_file_path = lv_file_soh
      im_json_input = lv_json_soh ).

    ENDIF.
    "SOH
    ev_result = | Files generated: { lv_file }, { lv_file_item }, { lv_file_barcode }|.


*    ev_result = |Files generated successfully.|.
    add_text_to_log( |Files generated and written to AL11 successfully.| ).
  ENDMETHOD.


  METHOD add_text_to_log.
    TRY.
        IF go_log IS BOUND.
          DATA(lo_item) = cl_bali_free_text_setter=>create(
                            severity = iv_severity
                            text     = CONV #( iv_text ) ).
          go_log->add_item( item = lo_item ).
          cl_bali_log_db=>get_instance( )->save_log(
            log = go_log
            assign_to_current_appl_job = abap_true ).
        ENDIF.
      CATCH cx_root.
        " Ignore
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

