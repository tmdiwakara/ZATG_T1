*&---------------------------------------------------------------------*
*& Interface - Store Operations -JARD third party inventory snapshot
*&           integration outbound                                 *
*&---------------------------------------------------------------------*
*& Title        :  Behaviour Definition class for Phy Inv Snapshot
*& Item Ref     :  SO-OB-I0001
*& Date         :  03/05/2025
*& Author       :  Basavaraj MM /TM6377
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #  Description                   *
*&---------------------------------------------------------------------*
*& 03/05/2025   TM6377  DS4K901110 DEV:SO-OB-I0001-Inventory Snapshot R2*
*&---------------------------------------------------------------------*
CLASS lhc_invsnapshot DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR invsnapshot RESULT result.


    METHODS createsnapshot FOR MODIFY

      IMPORTING keys FOR ACTION invsnapshot~createsnapshot.

ENDCLASS.

CLASS lhc_invsnapshot IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD createsnapshot.
    DATA: lv_file      TYPE string,
          lv_file_item TYPE string.
    DATA: lv_timestamp   TYPE timestampl,
          lv_epoch       TYPE timestampl,
          lv_diff_sec    TYPE i,
          lv_unix_millis TYPE string, "int8.
          lv_json        TYPE string,
          lv_json_item   TYPE string,
          lv_result      TYPE string.
    TYPES: BEGIN OF lty_matnr_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE matnr,
             high   TYPE matnr,
           END OF lty_matnr_range.

    DATA: lt_matnr_range TYPE STANDARD TABLE OF lty_matnr_range,
          ls_matnr_range TYPE lty_matnr_range.

    TYPES: BEGIN OF lty_werks_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE werks_d,
             high   TYPE werks_d,
           END OF lty_werks_range.

    DATA: lt_werks_range TYPE STANDARD TABLE OF lty_werks_range,
          ls_werks_range TYPE lty_werks_range.

    TYPES: BEGIN OF lty_lgort_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE lgort_d,
             high   TYPE lgort_d,
           END OF lty_lgort_range.

    DATA: lt_lgort_range TYPE STANDARD TABLE OF lty_lgort_range,
          ls_lgort_range TYPE lty_lgort_range.

    TYPES: BEGIN OF lty_mtart_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE mtart,
             high   TYPE mtart,
           END OF lty_mtart_range.

    DATA: lt_mtart_range TYPE STANDARD TABLE OF lty_mtart_range,
          ls_mtart_range TYPE lty_mtart_range.

    TYPES: BEGIN OF lty_matkl_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE matkl,
             high   TYPE matkl,
           END OF lty_matkl_range.

    DATA: lt_matkl_range TYPE STANDARD TABLE OF lty_matkl_range,
          ls_matkl_range TYPE lty_matkl_range.

    TYPES: BEGIN OF lty_lgpbe_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE lgpbe,
             high   TYPE lgpbe,
           END OF lty_lgpbe_range.

    DATA: lt_lgpbe_range TYPE STANDARD TABLE OF lty_lgpbe_range,
          ls_lgpbe_range TYPE lty_lgpbe_range.

    TYPES: BEGIN OF lty_gidat_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE gidat,
             high   TYPE gidat,
           END OF lty_gidat_range.

    DATA: lt_gidat_range TYPE STANDARD TABLE OF lty_gidat_range,
          ls_gidat_range TYPE lty_gidat_range.

    TYPES: BEGIN OF lty_xblnr1_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE xblnr1,
             high   TYPE xblnr1,
           END OF lty_xblnr1_range.

    DATA: lt_xblnr1_range TYPE STANDARD TABLE OF lty_xblnr1_range,
          ls_xblnr1_range TYPE lty_xblnr1_range.

    TYPES: BEGIN OF lty_range,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE c LENGTH 40,
             high   TYPE c LENGTH 40,
           END OF lty_range.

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
             department_id    TYPE string,
             department_name  TYPE string,
             class_id         TYPE string,
             class_name       TYPE string,
             subclass_id      TYPE string,
             subclass_name    TYPE string,
             group_name       TYPE string,
             vpn              TYPE z_i_ret_phyinv_count_details-barcode,
             color            TYPE string,
             size             TYPE string,
             season           TYPE string,
             batch_code       TYPE z_i_ret_phyinv_count_details-batch,
           END OF lty_item_file.
    DATA: lt_item_file TYPE TABLE OF lty_item_file,
          ls_item_file TYPE lty_item_file.

    TYPES: BEGIN OF lty_barcode_file,
             stock_count_id TYPE z_i_ret_physinvtoryinv_header-stock_count_id,
             item_id        TYPE z_i_ret_phyinv_count_details-material,
             barcode        TYPE z_i_ret_phyinv_count_details-barcode,
           END OF lty_barcode_file.
    DATA: lt_barcode TYPE TABLE OF lty_barcode_file.
    TYPES: ltt_range TYPE STANDARD TABLE OF lty_range WITH EMPTY KEY.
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

    DATA: "lt_matnr_range   TYPE tt_range,
      lt_mgroup_range TYPE ltt_range,
      lt_mtype_range  TYPE ltt_range,
      lt_plant_range  TYPE ltt_range,
      lt_sloc_range   TYPE ltt_range,
      lt_stbin_range  TYPE ltt_range.
    DATA: lv_flag TYPE c VALUE ''.
    " Collect the parameter values
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).
      LOOP AT <lf_key>-%param-materials ASSIGNING FIELD-SYMBOL(<lf_matnr>).
        CLEAR ls_matnr_range.
        ls_matnr_range-sign = 'I'.
        ls_matnr_range-option = 'EQ'.
        ls_matnr_range-low  = <lf_matnr>-material.
        APPEND ls_matnr_range TO lt_matnr_range.
      ENDLOOP.

      LOOP AT <lf_key>-%param-plants ASSIGNING FIELD-SYMBOL(<lf_plants>).
        CLEAR ls_werks_range.
        ls_werks_range-sign = 'I'.
        ls_werks_range-option = 'EQ'.
        ls_werks_range-low = <lf_plants>-plant.   " Plant
        APPEND ls_werks_range TO lt_werks_range.
      ENDLOOP.

      LOOP AT <lf_key>-%param-slocations ASSIGNING FIELD-SYMBOL(<lf_sloc>).
        CLEAR ls_lgort_range.
        ls_lgort_range-sign = 'I'.
        ls_lgort_range-option = 'EQ'.
        ls_lgort_range-low = <lf_sloc>-slocation.   " Storage locations
        APPEND ls_lgort_range TO lt_lgort_range.
      ENDLOOP.

      LOOP AT <lf_key>-%param-mtypes ASSIGNING FIELD-SYMBOL(<lf_mtart>).
        CLEAR ls_mtart_range.
        ls_mtart_range-sign = 'I'.
        ls_mtart_range-option = 'EQ'.
        ls_mtart_range-low = <lf_mtart>-mtype.   " Material types
        APPEND ls_mtart_range TO lt_mtart_range.
      ENDLOOP.

      LOOP AT <lf_key>-%param-mgroups ASSIGNING FIELD-SYMBOL(<lf_mgroups>).
        CLEAR ls_matkl_range.
        ls_matkl_range-sign = 'I'.
        ls_matkl_range-option = 'EQ'.
        ls_matkl_range-low = <lf_mgroups>-mgroup.   " Material group
        APPEND ls_matkl_range TO lt_matkl_range.
      ENDLOOP.

      LOOP AT <lf_key>-%param-stbins ASSIGNING FIELD-SYMBOL(<lf_stbins>).
        CLEAR ls_lgpbe_range.
        ls_lgpbe_range-sign = 'I'.
        ls_lgpbe_range-option = 'EQ'.
        ls_lgpbe_range-low = <lf_stbins>-stbin.   " Storage bins
        APPEND ls_lgpbe_range TO lt_lgpbe_range.
      ENDLOOP.
      DATA(lv_plctdt) =  <lf_key>-%param-plctdt. "Planned count date
      DATA(lv_pirefdt)   = <lf_key>-%param-pirefdt. " Physical inventory reference
    ENDLOOP.


    " ONLINE MODE : Generate Planning Snapshot
    IF <lf_key>-%param-createmode = 'Online'.

      " Fetch all details
      DATA: lv_filter_matnr TYPE abap_bool VALUE abap_false,
            lv_filter_mtart TYPE abap_bool VALUE abap_false,
            lv_filter_matkl TYPE abap_bool VALUE abap_false,
            lv_filter_lgort TYPE abap_bool VALUE abap_false.

      IF lt_matnr_range IS NOT INITIAL.
        lv_filter_matnr = abap_true.
      ENDIF.
      IF lt_mtart_range IS NOT INITIAL.
        lv_filter_mtart = abap_true.
      ENDIF.
      IF lt_matkl_range IS NOT INITIAL.
        lv_filter_matkl = abap_true.
      ENDIF.
      IF lt_lgort_range IS NOT INITIAL.
        lv_filter_lgort = abap_true.
      ENDIF.
      DATA lv_werks TYPE werks_d.
      DATA lv_plant_str TYPE string.

      DATA lv_werksd TYPE werks_d.

      IF <lf_key>-%param-plants IS NOT INITIAL.
        READ TABLE <lf_key>-%param-plants INDEX 1 INTO DATA(ls_plant).
        IF sy-subrc = 0.
          lv_werksd = ls_plant-plant.
        ENDIF.
      ENDIF.

      " product selection
      SELECT
        product           AS matnr,
        producttype       AS mtart,
        productgroup      AS matkl,
        plant             AS werks,
        storagelocation   AS lgort,
        productdescription AS maktx,
        barcode           AS barcode
        FROM z_i_ret_product_master_r
        WHERE product IN @lt_matnr_range
        AND productdeleted = @abap_false
        AND  producttype IN @lt_mtart_range
        AND productgroup IN @lt_matkl_range
        AND storagelocation IN @lt_lgort_range
        AND plant IN @lt_werks_range
        INTO TABLE @DATA(lt_materials).

      IF lt_materials IS INITIAL.
        APPEND VALUE #( %msg = me->new_message(
                          id       = 'ZATG_RET'
                          number   = '003'
                          severity = if_abap_behv_message=>severity-warning
                          v1       = 'No materials found for given Plant/filters' ) )
               TO reported-invsnapshot.
        RETURN.
      ENDIF.

      " Build Header File (one per Plant)
      lt_header_file = VALUE #(
        FOR ls_werksn IN lt_werks_range (
          stock_count_id            = lv_pirefdt "|PLAN_{ ls_werksn-low }_{ sy-datum }|
          store_id                  = ls_werksn-low
          store_name                = 'PLANNING SNAPSHOT'
          description               = 'Online Planning Snapshot'
          product_group_schedule_id = |PLAN_{ ls_werksn-low }_{ sy-datum }|
          schedule_date             = sy-datum
          type                      = 'PLAN'
          status                    = 1
          start_time                = |{ sy-uzeit TIME = ISO }|
          update_date_time          = sy-datum
          total_item_count          = lines( lt_materials ) )
      ).

      " Build Item File (one per Material)
      CLEAR lt_item_file.
      DATA(lv_idx) = 0.

      LOOP AT lt_materials INTO DATA(ls_matn).
        lv_idx += 1.
        CLEAR ls_item_file.
        ls_item_file-id               = lv_idx.
        ls_item_file-store_id         = ls_matn-werks.
        ls_item_file-stock_count_id   = lv_pirefdt.
        ls_item_file-item_id          = ls_matn-matnr.
        ls_item_file-item_description = ls_matn-maktx.
        ls_item_file-department_id    = ''.
        ls_item_file-department_name  = ''.
        ls_item_file-class_id         = ''.
        ls_item_file-class_name       = ''.
        ls_item_file-subclass_id      = ''.
        ls_item_file-subclass_name    = ''.
        ls_item_file-group_name       = ls_matn-matkl.
        ls_item_file-vpn              = ls_matn-barcode.
        ls_item_file-color            = ''.
        ls_item_file-size             = ''.
        ls_item_file-season           = ''.
        ls_item_file-batch_code       = ''.

        APPEND ls_item_file TO lt_item_file.
      ENDLOOP.

      " Build Barcode File (for all with barcode)
      lt_barcode = VALUE #(
        FOR ls_mate IN lt_materials WHERE ( barcode IS NOT INITIAL )
          ( stock_count_id = lv_pirefdt "|PLAN_{ ls_mate-werks }_{ sy-datum }|
            item_id        = ls_mate-matnr
            barcode        = ls_mate-barcode )
      ).

      " Build SOH file
      CLEAR lt_soh_file.
      LOOP AT lt_materials INTO DATA(ls_soh).
        CLEAR ls_soh_file.
        ls_soh_file-store_id         = ls_soh-werks.
        ls_soh_file-stock_count_id   = lv_pirefdt.
        ls_soh_file-item_id          = ls_soh-matnr.
        ls_soh_file-item_description = ls_soh-maktx.
        ls_soh_file-on_hand_qty      = ''.   "no stock fetched online
        ls_soh_file-uom              = ''.
        ls_soh_file-batch_code       = ''.
        ls_soh_file-valuation_type   = ''.
        ls_soh_file-storage_location = ls_soh-lgort.
        ls_soh_file-last_goods_movement = ''.
        ls_soh_file-season           = ''.
        APPEND ls_soh_file TO lt_soh_file.
      ENDLOOP.

      " Generate Timestamp and Write Files to AL11
          GET TIME STAMP FIELD lv_timestamp.
      lv_epoch = '19700101000000'.
      lv_diff_sec = cl_abap_tstmp=>subtract( tstmp1 = lv_timestamp tstmp2 = lv_epoch ).
      lv_unix_millis = lv_diff_sec * 1000.
      REPLACE ALL OCCURRENCES OF '.' IN lv_unix_millis WITH ''.
      DATA(lv_timestp) = lv_unix_millis+0(14).

      "Write Header file
      DATA(lv_fileh) = |O_STOCK_COUNT_HEADER_{ lv_timestp }|.
      DATA(lv_jsonh) = /ui2/cl_json=>serialize( data = lt_header_file pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
          EXPORTING im_file_path  = lv_fileh
                    im_json_input = lv_jsonh ).

      "Write Item file
      lv_file = |O_STOCK_COUNT_DETAIS_{ lv_timestp }|.
      lv_json = /ui2/cl_json=>serialize( data = lt_item_file pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
          EXPORTING im_file_path  = lv_file
                    im_json_input = lv_json ).

      "Write Barcode file
      lv_file = |O_STOCK_COUNT_BARCODE_{ lv_timestp }|.
      lv_json = /ui2/cl_json=>serialize( data = lt_barcode pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
          EXPORTING im_file_path  = lv_file
                    im_json_input = lv_json ).


      DATA(lv_file_soh) = |O_STOCK_COUNT_SOH_{ lv_timestp }|.
      DATA(lv_json_soh) = /ui2/cl_json=>serialize(
                            data        = lt_soh_file
                            pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).

      zcl_ret_invoke_phyinv_class=>create_intance( )->write_to_file(
        EXPORTING
          im_file_path  = lv_file_soh
          im_json_input = lv_json_soh ).


      APPEND VALUE #( %msg = me->new_message(
                        id       = 'ZATG_RET'
                        number   = '001'
                        severity = if_abap_behv_message=>severity-information
                        v1       = |Planning snapshot generated successfully | ) )
             TO reported-invsnapshot.

      RETURN.
    ENDIF.
*Fetch Header data
    SELECT *
     FROM z_i_ret_physinvtoryinv_header
  WHERE store_id IN @lt_werks_range
  AND storagelocation IN @lt_lgort_range
  AND schedule_date EQ @lv_plctdt
  AND stock_count_id EQ @lv_pirefdt
       INTO TABLE @DATA(lt_header).
    DATA: lv_counter    TYPE i VALUE 1.
    IF sy-subrc EQ 0.

      IF <lf_key>-%param-createmode = 'Batch'.
        DATA: ls_start_info TYPE cl_apj_rt_api=>ty_start_info,
              lt_parameters TYPE cl_apj_rt_api=>tt_job_parameter_value,
              lv_job_name   TYPE cl_apj_rt_api=>ty_jobname,
              lv_job_text   TYPE cl_apj_rt_api=>ty_job_text,
              lv_job_count  TYPE cl_apj_rt_api=>ty_jobcount,
              ls_parameter  TYPE LINE OF cl_apj_rt_api=>tt_job_parameter_value.

        DATA(lv_date) = cl_abap_context_info=>get_system_date( ) .

        DATA(lv_time) = cl_abap_context_info=>get_system_time( ) .

        lv_job_text = |Phy Inv snapshot| && | | && |{ lv_date+6(2) }| && |.| &&

                      |{ lv_date+4(2) }| && |.| && |{ lv_date(4) }|   && | | &&

                      |{ lv_time(2) }|   && |:| && |{ lv_time+2(2) }| && |:| &&

                      |{ lv_time+4(2) }| .

        " Populate lt_parameters
        " Convert material range to range table
        IF <lf_key>-%param-materials IS NOT INITIAL.
          ls_parameter-name = 'P_MATNR'.
          ls_parameter-t_value = VALUE #( FOR ls_mat IN <lf_key>-%param-materials
                                         ( sign = 'I' option = 'EQ' low = ls_mat-material ) ).
          APPEND ls_parameter TO lt_parameters.
        ENDIF.

        " Convert plants to range table
        IF <lf_key>-%param-plants IS NOT INITIAL.
          ls_parameter-name = 'P_WERKS'.
          ls_parameter-t_value = VALUE #( FOR ls_pl IN <lf_key>-%param-plants
                                         ( sign = 'I' option = 'EQ' low = ls_pl-plant ) ).
          APPEND ls_parameter TO lt_parameters.
        ENDIF.

        " Convert storage locations to range table
        IF <lf_key>-%param-slocations IS NOT INITIAL.
          ls_parameter-name = 'P_LGORT'.
          ls_parameter-t_value = VALUE #( FOR ls_sl IN <lf_key>-%param-slocations
                                         ( sign = 'I' option = 'EQ' low = ls_sl-slocation ) ).
          APPEND ls_parameter TO lt_parameters.
        ENDIF.

        " Convert material types to range table
        IF <lf_key>-%param-mtypes IS NOT INITIAL.
          ls_parameter-name = 'P_MTYPES'.
          ls_parameter-t_value = VALUE #( FOR ls_mt IN <lf_key>-%param-mtypes
                                         ( sign = 'I' option = 'EQ' low = ls_mt-mtype ) ).
          APPEND ls_parameter TO lt_parameters.
        ENDIF.

        " Convert material groups to range table
        IF <lf_key>-%param-mgroups IS NOT INITIAL.
          ls_parameter-name = 'P_MGROUP'.
          ls_parameter-t_value = VALUE #( FOR ls_mg IN <lf_key>-%param-mgroups
                                         ( sign = 'I' option = 'EQ' low = ls_mg-mgroup ) ).
          APPEND ls_parameter TO lt_parameters.
        ENDIF.

        " Convert storage bins to range table
        IF <lf_key>-%param-stbins IS NOT INITIAL.
          ls_parameter-name = 'P_STBINS'.
          ls_parameter-t_value = VALUE #( FOR ls_st IN <lf_key>-%param-stbins
                                         ( sign = 'I' option = 'EQ' low = ls_st-stbin ) ).
          APPEND ls_parameter TO lt_parameters.
        ENDIF.

        " Convert Phy inv reference id to range table
        ls_parameter-name = 'P_PLCTDT'.
        ls_parameter-t_value = VALUE #( ( sign = 'I' option = 'EQ' low = <lf_key>-%param-plctdt ) ).
        APPEND ls_parameter TO lt_parameters.
        " Convert planned count date to range table
        ls_parameter-name = 'P_PIRFDT'.
        ls_parameter-t_value = VALUE #( ( sign = 'I' option = 'EQ' low = <lf_key>-%param-pirefdt )  ).
        APPEND ls_parameter TO lt_parameters.


        TRY.
            ls_start_info-start_immediately = abap_true. "'X' .
*     Schedule Application Job to run in Background
            cl_apj_rt_api=>schedule_job(
                                          EXPORTING
                                            iv_job_template_name = 'ZAPT_RET_PHINV_SNPSHT'
                                            iv_job_text = lv_job_text
                                            is_start_info = ls_start_info
                                            it_job_parameter_value = lt_parameters
                                          IMPORTING
                                            ev_jobname  = lv_job_name
                                            ev_jobcount = lv_job_count
                    ).
          CATCH cx_apj_rt INTO DATA(lo_scheduling_error).
            DATA(lv_error) = lo_scheduling_error->get_text( ) .
        ENDTRY.
      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ret_physinvtory DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ret_physinvtory IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
