*&---------------------------------------------------------------------*
*& Enhancement RTL-E0019 - Behavior Implementation                     *
*&---------------------------------------------------------------------*
*& Title        :  Upload Replenishment Parameters in S4
*& Item Ref     :  RTL-E0019
*& Date         :  11/11/2025
*& Author       :  Ishara Maduranga/TM6753
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*

CLASS lhc_Z_R_OTC_REPLENISHMENT DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_replenishment RESULT result.
    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION z_r_otc_replenishment~loadexcelcontent RESULT result.

ENDCLASS.

CLASS lhc_Z_R_OTC_REPLENISHMENT IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD LoadExcelContent.

    DATA: lt_reported      TYPE RESPONSE FOR REPORTED z_r_otc_replenishment,
          lt_failed        TYPE RESPONSE FOR FAILED z_r_otc_replenishment,
          lt_excel_data    TYPE TABLE OF z_a_otc_replenishment_excel,
          lt_excel_process TYPE zotc_replenishments_t.

    DATA lo_proces_data TYPE REF TO zcl_otc_replenishment.

    DATA: lv_filename  TYPE string,
          lv_timestamp TYPE string.

***0* check authority for changing logistic master data
*    AUTHORITY-CHECK OBJECT 'M_MATE_STA'
*        ID 'ACTVT' FIELD '01'
*        ID 'STATM' FIELD 'D'.
*
*    IF sy-subrc NE 0.
*      APPEND VALUE #( %msg = new_message_with_text(
*        severity = if_abap_behv_message=>severity-error
*        text = 'No Authorization.' ) )
*      TO lt_reported-z_r_otc_replenishment.
*      RETURN.
*    ENDIF.

    " Extract excel data
    zcl_ca_extract_excel_data=>readexceldata(
      EXPORTING
        iv_ricef_id   = keys[ 1 ]-%param-ricef_id
        iv_file_id    = keys[ 1 ]-%param-file_id
        iv_table_type = 'Z_A_OTC_REPLENISHMENT_EXCEL'
        IMPORTING
        er_excel_data = DATA(lv_data)
        es_excel_info = DATA(ls_excelinfo)
    ).

    " Validate file content structure
    IF lv_data IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = 'No data found in uploaded file. Please check file format and content.' ) )
      TO lt_reported-z_r_otc_replenishment.
      RETURN.
    ENDIF.

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lv_data->* TO <lf_t_temp_data>.
    lt_excel_data = CORRESPONDING #( <lf_t_temp_data> ).

*    MOVE-CORRESPONDING lt_excel_data TO lt_excel_process.
    lt_excel_process = corresponding #( lt_excel_data MAPPING storeid = Store_ID ).

    CREATE OBJECT lo_proces_data.

    IF lo_proces_data IS BOUND.
      lo_proces_data->call_rfc(
                                it_excel_data = lt_excel_process
                                iv_uname      = sy-uname
                              ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_R_OTC_REPLENISHMENT DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z_R_OTC_REPLENISHMENT IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
