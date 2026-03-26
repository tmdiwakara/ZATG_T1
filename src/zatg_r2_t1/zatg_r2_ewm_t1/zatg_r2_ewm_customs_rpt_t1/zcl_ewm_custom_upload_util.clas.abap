CLASS zcl_ewm_custom_upload_util DEFINITION PUBLIC FINAL CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES zif_ewm_custom_upload_util.

    TYPES gty_custom_upload TYPE TABLE OF zewm_customs_upload_s WITH DEFAULT KEY.
    TYPES gty_custom_status TYPE TABLE OF zewm_customs_upload_status_s WITH DEFAULT KEY.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS load_excel_data IMPORTING iv_excel_content       TYPE xstring
                            RETURNING VALUE(rt_customs_data) TYPE gty_custom_upload.

    METHODS validate_customs_upload IMPORTING it_customs_data      TYPE gty_custom_upload
                                    RETURNING VALUE(rv_excel_data) TYPE xstring.

    METHODS prepare_mass_upload_excel IMPORTING it_customs_data      TYPE gty_custom_status
                                      RETURNING VALUE(rv_excel_data) TYPE xstring.

    METHODS validate_data IMPORTING it_customs_data          TYPE gty_custom_upload
                          RETURNING VALUE(rt_customs_status) TYPE gty_custom_status.
ENDCLASS.


CLASS zcl_ewm_custom_upload_util IMPLEMENTATION.
  METHOD zif_ewm_custom_upload_util~upload_create.
    TYPES: BEGIN OF lty_index_map,
             index      TYPE i,
             abap_field TYPE string,
           END OF lty_index_map.
    TYPES lt_index_map TYPE STANDARD TABLE OF lty_index_map WITH EMPTY KEY.

    DATA lt_index_map    TYPE lt_index_map.
    DATA lt_customs_data TYPE TABLE OF zewm_customs_upload_status_s.
    DATA lo_data         TYPE REF TO data.

    FIELD-SYMBOLS <lt_worksheet> TYPE INDEX TABLE.
    FIELD-SYMBOLS <fs_cell>      TYPE any.
    FIELD-SYMBOLS <fs_target>    TYPE any.

    " Extract the excel data.
    DATA(lo_excel_util) = zcl_ewm_custom_upload_helper=>get_instance( ).
    lo_excel_util->decode_base64( EXPORTING iv_base64   = is_excel_content-content
                                  CHANGING  co_xcel_ref = lo_data ).
    ASSIGN lo_data->* TO <lt_worksheet>.

    " Customs  Structure
    lt_index_map = VALUE #( ( index      = 1 abap_field = 'WAREHOUSE_NUMBER' )
                            ( index      = 2 abap_field = 'CUST_REFNO' )
                            ( index      = 3 abap_field = 'CUST_REFTYP' )
                            ( index      = 4 abap_field = 'DP_IND' )
                            ( index      = 5 abap_field = 'PRODUCT' )
                            ( index      = 6 abap_field = 'PED' )
                            ( index      = 7 abap_field = 'DELV_NUM' )
                            ( index      = 8 abap_field = 'PLAN_QTY' )
                            ( index      = 9 abap_field = 'BUOM' )
                            ( index      = 10 abap_field = 'CREATEDBY' )
                            ( index      = 11 abap_field = 'STATUS' )
                            ( index      = 12 abap_field = 'MESSAGE' ) ).

    " Process data rows to internal table.
    LOOP AT <lt_worksheet> FROM 2 ASSIGNING FIELD-SYMBOL(<fs_row>).
      APPEND INITIAL LINE TO lt_customs_data ASSIGNING FIELD-SYMBOL(<fs_struct>).
      LOOP AT lt_index_map INTO DATA(ls_index_map).
        ASSIGN COMPONENT ls_index_map-index OF STRUCTURE <fs_row> TO <fs_cell>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        ASSIGN COMPONENT ls_index_map-abap_field OF STRUCTURE <fs_struct> TO <fs_target>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        <fs_target> = <fs_cell>.
      ENDLOOP.
    ENDLOOP.

    DATA(lo_helper_inst) = zcl_ewm_custom_upload_helper=>get_instance( ).
    lo_helper_inst->mass_upload_customs( CHANGING ct_customs_data = lt_customs_data ).

    " Prepare excel base64
    DELETE lt_customs_data WHERE status = 'S'.
    IF lt_customs_data IS NOT INITIAL.
      ev_excel_status = prepare_mass_upload_excel( it_customs_data = lt_customs_data ).
    ENDIF.
  ENDMETHOD.

  METHOD zif_ewm_custom_upload_util~upload_excel_data.
    " Load Excel data to internal table.
    DATA(lt_customs_data) = load_excel_data( iv_excel_content = cs_excel_content-content ).

    " Validate the excel data and return back content with status
    cs_excel_content-content = validate_customs_upload( it_customs_data = lt_customs_data ).
  ENDMETHOD.

  METHOD load_excel_data.
    TYPES: BEGIN OF lty_index_map,
             index      TYPE i,
             abap_field TYPE string,
           END OF lty_index_map.
    TYPES lt_index_map TYPE STANDARD TABLE OF lty_index_map WITH EMPTY KEY.

    DATA lt_index_map TYPE lt_index_map.
    DATA lo_data      TYPE REF TO data.

    FIELD-SYMBOLS <lt_worksheet> TYPE INDEX TABLE.
    FIELD-SYMBOLS <fs_cell>      TYPE any.
    FIELD-SYMBOLS <fs_target>    TYPE any.

    " Extract the excel data.
    DATA(lo_excel_util) = zcl_ewm_custom_upload_helper=>get_instance( ).
    lo_excel_util->decode_base64( EXPORTING iv_base64   = iv_excel_content
                                  CHANGING  co_xcel_ref = lo_data ).
    ASSIGN lo_data->* TO <lt_worksheet>.

    " Customs  Structure
    lt_index_map = VALUE #( ( index      = 1 abap_field = 'WAREHOUSE_NUMBER' )
                            ( index      = 2 abap_field = 'CUST_REFNO' )
                            ( index      = 3 abap_field = 'CUST_REFTYP' )
                            ( index      = 4 abap_field = 'DELV_NUM' ) ).

    " Process data rows to internal table.
    LOOP AT <lt_worksheet> FROM 2 ASSIGNING FIELD-SYMBOL(<fs_row>).
      APPEND INITIAL LINE TO rt_customs_data ASSIGNING FIELD-SYMBOL(<fs_struct>).
      LOOP AT lt_index_map INTO DATA(ls_index_map).
        ASSIGN COMPONENT ls_index_map-index OF STRUCTURE <fs_row> TO <fs_cell>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        ASSIGN COMPONENT ls_index_map-abap_field OF STRUCTURE <fs_struct> TO <fs_target>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        <fs_target> = <fs_cell>.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD validate_customs_upload.
    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.
    DATA lv_line      TYPE string.
    DATA lv_qty       TYPE c LENGTH 31.

    " Validate the excel data.
    DATA(lt_customs_data) = it_customs_data.
    DELETE ADJACENT DUPLICATES FROM lt_customs_data COMPARING ALL FIELDS.
    DATA(lt_customs_status) = validate_data( it_customs_data = lt_customs_data ).

    " Add header
    lv_header = |Warehouse Number,Customer Reference Number,Customer Reference Type,DP Ind,| &&
                |Material,Disposal,Document Number,Quantity,Uom,CreatedBy|.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

    " Add UDA ID Lines
    LOOP AT lt_customs_status INTO DATA(ls_customs_status).

      " Remove carriage return
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_customs_status-cust_refno WITH ''.

      " Remove line feed
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_customs_status-cust_refno WITH ''.

      " Remove tab characters
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_customs_status-cust_refno WITH ''.

      " Optional: remove any remaining non-printable characters
      REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_customs_status-cust_refno WITH ''.

      lv_qty = ls_customs_status-plan_qty.
      CONCATENATE ls_customs_status-warehouse_number ls_customs_status-cust_refno ls_customs_status-cust_reftyp
                  ls_customs_status-dp_ind ls_customs_status-product ls_customs_status-ped
                  ls_customs_status-delv_num lv_qty ls_customs_status-buom
                  ls_customs_status-createdby ls_customs_status-status ls_customs_status-message
                  INTO lv_line SEPARATED BY ','.
      CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
      CLEAR: lv_line,
             ls_customs_status,
             lv_qty.
    ENDLOOP.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_ewm_custom_upload_helper=>get_instance( ).
      rv_excel_data = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_data.

    " Select the existing records.
    DATA(lt_customs_data) = it_customs_data.
    LOOP AT lt_customs_data ASSIGNING FIELD-SYMBOL(<lfs_data>).
        <lfs_data>-delv_num = |{ <lfs_data>-delv_num ALPHA = IN }|.
    ENDLOOP.

    SELECT * FROM z_i_ewm_custom_head
      FOR ALL ENTRIES IN @lt_customs_data
      WHERE warehousenumber       = @lt_customs_data-warehouse_number
        AND deliverynumber        = @lt_customs_data-delv_num
      INTO TABLE @DATA(lt_customs_db).

    DATA(lo_hlp_instance) = zcl_ewm_custom_upload_helper=>get_instance( ).
    lo_hlp_instance->get_inbound_delivery_data( EXPORTING it_customs_data = lt_customs_data
                                                IMPORTING et_ibd_header   = DATA(lt_delvery_header_db)
                                                          et_ibd_item     = DATA(lt_delvery_item_db) ).

    " Fetch the parameter table data
    SELECT ricefid,
           actioncode,
           propname1,
           propertyval1,
           propname2,
           propertyval2
      FROM z_i_ca_parameter
      WHERE ricefid    = 'EWM-R0007'
        AND actioncode = 'CUSTOM_TYPE_VALIDATION'
      INTO TABLE @DATA(lt_parameters).

    LOOP AT lt_customs_data INTO DATA(ls_customs_data).

      " Validate if delivery number already exists in Customs header table
      DATA(ls_delivery_exist) = VALUE #( lt_customs_db[ warehousenumber       = ls_customs_data-warehouse_number
                                                        deliverynumber        = ls_customs_data-delv_num ] OPTIONAL ).
      IF ls_delivery_exist IS NOT INITIAL.
        APPEND VALUE #( warehouse_number = ls_customs_data-warehouse_number
                        cust_refno       = ls_customs_data-cust_refno
                        cust_reftyp      = ls_customs_data-cust_reftyp
                        delv_num         = ls_customs_data-delv_num
                        status           = 'E'
                        message          = 'Delivery Already Exists in Customs Data' ) TO rt_customs_status.
        CONTINUE.
      ENDIF.

      " Validate if delivery number already exists in database
      DATA(lv_delivery_no) = |{ ls_customs_data-delv_num ALPHA = IN }|.
      DATA(ls_delivery_header) = VALUE #( lt_delvery_header_db[ ewmdocumentnumber = lv_delivery_no ] OPTIONAL ).
      IF ls_delivery_header IS INITIAL.

        APPEND VALUE #( warehouse_number = ls_customs_data-warehouse_number
                        cust_refno       = ls_customs_data-cust_refno
                        cust_reftyp      = ls_customs_data-cust_reftyp
                        delv_num         = ls_customs_data-delv_num
                        status           = 'E'
                        message          = 'Invalid Delivery Number' ) TO rt_customs_status.
        CONTINUE.
      ENDIF.

      LOOP AT lt_delvery_item_db INTO DATA(ls_delivery_item) WHERE docno = lv_delivery_no.
        DATA(ls_parameter_ped) = VALUE #( lt_parameters[ propname1    = 'WAREHOUSE'
                                                         propertyval1 = ls_customs_data-warehouse_number
                                                         propname2    = 'CUSTOM_REFERENCE_TYPE' ] OPTIONAL ).
        IF ls_parameter_ped is NOT INITIAL AND ls_parameter_ped-propertyval2 NE ls_customs_data-cust_reftyp.

          DATA(lv_message) = |For the given warehouse only customs type '{ ls_parameter_ped-propertyval2 }' is allowed |.
          APPEND VALUE #( warehouse_number = ls_customs_data-warehouse_number
                          cust_refno       = ls_customs_data-cust_refno
                          cust_reftyp      = ls_customs_data-cust_reftyp
                          dp_ind           = abap_false
                          ped              = ls_delivery_item-entitled
                          product          = ls_delivery_item-productno
                          plan_qty         = ls_delivery_item-qty
                          buom             = ls_delivery_item-uom
                          createdby        = sy-uname
                          delv_num         = ls_customs_data-delv_num
                          status           = 'E'
                          message          = lv_message  ) TO rt_customs_status.

        ELSE.
          APPEND VALUE #( warehouse_number = ls_customs_data-warehouse_number
                          cust_refno       = ls_customs_data-cust_refno
                          cust_reftyp      = ls_customs_data-cust_reftyp
                          dp_ind           = abap_false
                          ped              = ls_delivery_item-entitled
                          product          = ls_delivery_item-productno
                          plan_qty         = ls_delivery_item-qty
                          buom             = ls_delivery_item-uom
                          createdby        = sy-uname
                          delv_num         = ls_customs_data-delv_num
                          status           = 'S'
                          message          = 'Valid data for upload' ) TO rt_customs_status.
        ENDIF.

        CLEAR: ls_delivery_item,
               ls_parameter_ped.
      ENDLOOP.

      CLEAR: ls_customs_data,
             ls_delivery_exist,
             ls_delivery_header,
             lv_message,
             lv_delivery_no.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_ewm_custom_upload_util~download_template.
    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.

    " Add header
    lv_header = |Warehouse Number,Customer Reference Number,Customer Reference Type,Delivery Number|.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_ewm_custom_upload_helper=>get_instance( ).
      rv_template = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.
  ENDMETHOD.

  METHOD prepare_mass_upload_excel.

    DATA lv_excel_str TYPE string.
    DATA lv_header    TYPE string.
    DATA lv_line      TYPE string.
    DATA lv_qty       TYPE c LENGTH 31.

    " Add header
    lv_header = |Warehouse Number,Customer Reference Number,Customer Reference Type,DP Ind,| &&
                |Material,Disposal,Document Number,Quantity,Uom,CreatedBy,Status,Message|.
    CONCATENATE lv_header cl_abap_char_utilities=>newline INTO lv_excel_str.

    " Add UDA ID Lines
    LOOP AT it_customs_data INTO DATA(ls_customs_status).

      " Remove carriage return
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf IN ls_customs_status-cust_refno WITH ''.

      " Remove line feed
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN ls_customs_status-cust_refno WITH ''.

      " Remove tab characters
      REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN ls_customs_status-cust_refno WITH ''.

      " Optional: remove any remaining non-printable characters
      REPLACE ALL OCCURRENCES OF REGEX '[^\x20-\x7E]' IN ls_customs_status-cust_refno WITH ''.

      lv_qty = ls_customs_status-plan_qty.
      CONCATENATE ls_customs_status-warehouse_number ls_customs_status-cust_refno ls_customs_status-cust_reftyp
                  ls_customs_status-dp_ind ls_customs_status-product ls_customs_status-ped
                  ls_customs_status-delv_num lv_qty ls_customs_status-buom
                  ls_customs_status-createdby ls_customs_status-status ls_customs_status-message
                  INTO lv_line SEPARATED BY ','.
      CONCATENATE lv_excel_str lv_line cl_abap_char_utilities=>newline INTO lv_excel_str.
      CLEAR: lv_line,
             ls_customs_status,
             lv_qty.
    ENDLOOP.

    IF lv_excel_str IS NOT INITIAL.
      DATA(lo_instance) = zcl_ewm_custom_upload_helper=>get_instance( ).
      rv_excel_data = lo_instance->convert_base64( iv_input = lv_excel_str ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
