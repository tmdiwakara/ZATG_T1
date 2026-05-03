*&---------------------------------------------------------------------*
*& Title        :  ATG-FS-MDM_MDA-E-E0008_Material master sales data   *
*&                 screen enhancement for Ounass and ATI               *
*& Date         :  27/08/2025                                          *
*& Author       :  Raghuram Mahendran(TM6953)                          *
*& Details      :  Upload UDA ID, Value ID and Material Assignment     *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer       Request #     Description             *
*&---------------------------------------------------------------------*
*& 08/27/2025   TM6953           DS4K903887    DEV:MDA-E-E0008:Material*
*&                                               master for UDA R2     *
*&---------------------------------------------------------------------*
CLASS zcl_mda_uda_data_upld DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA gt_uda_upload TYPE TABLE OF z_i_mda_uda_data_upload.
ENDCLASS.


CLASS zcl_mda_uda_data_upld IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA lv_uda_create    TYPE c LENGTH 1.
    DATA lv_uda_assign    TYPE c LENGTH 1.
    DATA lv_uda_download  TYPE c LENGTH 1.
    DATA lv_classificaton TYPE c LENGTH 10.
    DATA lv_orderby       TYPE string.
    DATA lv_excel_str     TYPE string.
    DATA lv_header        TYPE string.
    DATA lv_date          TYPE c LENGTH 30.
    DATA lv_matnr_low     TYPE c LENGTH 18.
    DATA lv_matnr_high    TYPE c LENGTH 18.
    DATA lv_uda_id        TYPE c LENGTH 6.
    DATA lv_value_id      TYPE c LENGTH 6.

    DATA lr_udaid         TYPE if_rap_query_filter=>tt_range_option.
    DATA lr_material      TYPE if_rap_query_filter=>tt_range_option.
    DATA lr_material_temp TYPE if_rap_query_filter=>tt_range_option.

    IF NOT io_request->is_data_requested( ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lt_filters) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
    ENDTRY.

    LOOP AT lt_filters INTO DATA(ls_filter).

      " UDA Create/Change Indicator
      lv_uda_create = COND #( WHEN ls_filter-name = 'UDACREATE'
                              THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                              ELSE lv_uda_create ).

      " UDA Create/Change Indicator
      lv_uda_download = COND #( WHEN ls_filter-name = 'DOWNLOADUDA'
                                THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                                ELSE lv_uda_download ).

      " UDA Material Assignment indicator
      lv_uda_assign = COND #( WHEN ls_filter-name = 'UDAASSIGN'
                              THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                              ELSE lv_uda_assign ).

      " UDA Classification
      lv_classificaton = COND #( WHEN ls_filter-name = 'CLASSIFICATION'
                                 THEN VALUE #( ls_filter-range[ 1 ]-low OPTIONAL )
                                 ELSE lv_classificaton ).

      " UDA ID
      lr_udaid = COND #( WHEN ls_filter-name = 'UDAID'
                         THEN ls_filter-range
                         ELSE lr_udaid ).

      LOOP AT lr_udaid ASSIGNING FIELD-SYMBOL(<lfs_udaid>).
        IF <lfs_udaid>-low IS NOT INITIAL AND <lfs_udaid>-high IS INITIAL.
          <lfs_udaid>-option = 'EQ'.
        ENDIF.
      ENDLOOP.

      " UDA Material
      lr_material_temp = COND #( WHEN ls_filter-name = 'MATERIAL'
                                 THEN ls_filter-range
                                 ELSE lr_material ).

      LOOP AT lr_material_temp ASSIGNING FIELD-SYMBOL(<lfs_mat_range>).

        IF <lfs_mat_range>-low IS NOT INITIAL AND <lfs_mat_range>-high IS INITIAL.
          <lfs_mat_range>-option = 'EQ'.
        ENDIF.

        " Material Internal
        lv_matnr_low  = |{ <lfs_mat_range>-low  ALPHA = IN }|.
        lv_matnr_high = |{ <lfs_mat_range>-high ALPHA = IN }|.

        APPEND VALUE #( sign   = <lfs_mat_range>-sign
                        option = <lfs_mat_range>-option
                        low    = lv_matnr_low
                        high   = lv_matnr_high ) TO lr_material.

        " Material External
        lv_matnr_low = |{ <lfs_mat_range>-low ALPHA = OUT }|.
        lv_matnr_high = |{ <lfs_mat_range>-high ALPHA = OUT }|.
        APPEND VALUE #( sign   = <lfs_mat_range>-sign
                        option = <lfs_mat_range>-option
                        low    = lv_matnr_low
                        high   = lv_matnr_high ) TO lr_material.
      ENDLOOP.
    ENDLOOP.

    " Trigger get call only for download option.
    IF lv_uda_download = abap_false.
      APPEND VALUE #( content = zcl_mda_uda_data_upld_util=>gv_string ) TO gt_uda_upload.
      io_response->set_data( gt_uda_upload ).
      RETURN.
    ENDIF.

    " Handle Pagination
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA(lv_top)  = io_request->get_paging( )->get_page_size( ).
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA(lv_skip) = io_request->get_paging( )->get_offset( ).
    DATA(lt_sort) = io_request->get_sort_elements( ).
    lv_top        = COND #( WHEN lv_top < 0 THEN 1 ELSE lv_top ).

    " Handle Sorting.
    LOOP AT lt_sort INTO DATA(ls_sort).
      lv_orderby = COND #( WHEN ls_sort-descending = abap_true
                           THEN |'{ lv_orderby } { ls_sort-element_name } DESCENDING '|
                           ELSE |'{ lv_orderby } { ls_sort-element_name } ASCENDING '| ).
    ENDLOOP.
    lv_orderby = COND #( WHEN lv_orderby IS INITIAL AND lv_uda_create = abap_true THEN |'UDAID ASCENDING'|
                         WHEN lv_orderby IS INITIAL AND lv_uda_assign = abap_true THEN |'MATERIAL ASCENDING'|
                         ELSE                                                          lv_orderby ).

    " Get the utility class instance
    DATA(lo_uda_util_inst) = zcl_mda_uda_data_upld_util=>get_instance( ).
    IF lv_uda_create = abap_true.

      " Download the UDA ID and Value ID's
      DATA(lt_uda_ids) = lo_uda_util_inst->get_uda_id_details( ir_uda_id         = lr_udaid
                                                               iv_orderby        = lv_orderby
                                                               iv_classification = to_upper( lv_classificaton ) ).

      IF lt_uda_ids IS INITIAL.
        io_response->set_data( gt_uda_upload ).
        RETURN.
      ENDIF.

      " Add header
      lv_header = |UDA ID,UDA ID Description,UDA Value ID,UDA Value Description,| &&
                  |UDA Type,UDA Classification,User ID,Create/Change Date|.
      CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

      " Add UDA ID Lines
      LOOP AT lt_uda_ids INTO DATA(ls_upd_id).
        lv_date = ls_upd_id-change_date.
        lv_uda_id   = |{ ls_upd_id-udaid ALPHA = OUT }|.
        lv_value_id = |{ ls_upd_id-uda_valueid ALPHA = OUT }|.

        " Remove carriage return
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_upd_id-uda_valueid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_upd_id-udaid_text WITH ''.

        " Remove line feed
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_upd_id-uda_valueid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_upd_id-udaid_text WITH ''.

        " Remove tab characters
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_upd_id-uda_valueid_text WITH ''.
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_upd_id-udaid_text WITH ''.

        " Optional: remove any remaining non-printable characters
        REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_upd_id-uda_valueid_text WITH ''.
        REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_upd_id-udaid_text WITH ''.

        CONCATENATE lv_uda_id ls_upd_id-udaid_text lv_value_id ls_upd_id-uda_valueid_text
                    ls_upd_id-uda_type ls_upd_id-uda_classification ls_upd_id-userid lv_date
                    INTO DATA(lv_line) SEPARATED BY ','.
        CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
        CLEAR: lv_line,
               ls_upd_id,
               lv_date.
      ENDLOOP.

    ELSEIF lv_uda_assign = abap_true.

      " Download the Material Assignment to UDA ID's
      DATA(lt_uda_assignment) = lo_uda_util_inst->get_uda_assignment(
                                    ir_uda_id         = lr_udaid
                                    ir_material       = lr_material
                                    iv_orderby        = lv_orderby
                                    iv_classification = to_upper( lv_classificaton ) ).
      IF lt_uda_assignment IS INITIAL.
        io_response->set_data( gt_uda_upload ).
        RETURN.
      ENDIF.

      " Add header
      lv_header = |Generic Material,Variant Material,Sales Organization,Distribution Channel,Plant,| &&
                  |UDA ID,UDA Value ID,UDA Free Text,Ounass/ATI/All,UDA Type,User ID,Create/Change Date|.
      CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

      " Prepare line items.
      LOOP AT lt_uda_assignment INTO DATA(ls_uda_assignment).

        " Convert to SAP Output format.
        lv_date       = ls_uda_assignment-change_date.
        lv_uda_id     = |{ ls_uda_assignment-uda_id       ALPHA = OUT }|.
        lv_value_id   = |{ ls_uda_assignment-uda_value_id ALPHA = OUT }|.
        lv_matnr_low  = |{ ls_uda_assignment-material     ALPHA = OUT }|.
        lv_matnr_high = |{ ls_uda_assignment-material_var ALPHA = OUT }|.
        CONCATENATE lv_matnr_low lv_matnr_high ls_uda_assignment-sales_org ls_uda_assignment-dist_channel
                    ls_uda_assignment-plant lv_uda_id lv_value_id ls_uda_assignment-uda_id_text
                    ls_uda_assignment-uda_class ls_uda_assignment-uda_type ls_uda_assignment-userid lv_date
                    INTO lv_line SEPARATED BY ','.
        CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.

        CLEAR: lv_line,
               ls_uda_assignment,
               lv_date,
               lv_uda_id,
               lv_value_id,
               lv_matnr_high,
               lv_matnr_low.
      ENDLOOP.
    ENDIF.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_mda_uda_excel_util=>get_instance( ).
      DATA(lv_base64) = lo_instance->convert_base64( iv_input = lv_excel_str ).
      APPEND VALUE #( content = lv_base64 ) TO gt_uda_upload.
    ENDIF.

    " copy the response pay load back.
    io_response->set_data( gt_uda_upload ).
  ENDMETHOD.
ENDCLASS.
