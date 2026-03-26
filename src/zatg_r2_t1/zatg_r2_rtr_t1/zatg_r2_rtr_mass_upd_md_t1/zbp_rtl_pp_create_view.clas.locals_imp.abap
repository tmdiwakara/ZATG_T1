CLASS lhc_zrtl_pp_create_view DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zrtl_pp_create_view RESULT result.
    METHODS downloadexceltemplate FOR MODIFY
      IMPORTING keys FOR ACTION zrtl_pp_create_view~DownloadExcelTemplate.

ENDCLASS.

CLASS lhc_zrtl_pp_create_view IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD DownloadExcelTemplate.

    DATA: lv_xstring    TYPE xstring,
        lv_base64     TYPE string,
        lv_mime_type  TYPE string,
        lv_filename   TYPE string.

  " Step 1: Generate Excel data (example using ABAP2XLSX)
*  DATA(lo_excel) = NEW zcl_abap2xlsx( ).
*  lo_excel->create_document( ).
*  DATA(lo_sheet) = lo_excel->add_new_worksheet( 'Create' ).
*
*  " Add headers to the template
*  lo_sheet->set_cell( ip_row = 1 ip_col = 1 ip_value = 'Markdown_desc' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 2 ip_value = 'Material_Id' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Sales_Org' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Distribution_Chnl' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Price_List' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Site_ID' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Fixed_Price' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Markdown_%' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'Start_Date' ).
*  lo_sheet->set_cell( ip_row = 1 ip_col = 3 ip_value = 'End_Date' ).
*  lo_excel->save(
*    EXPORTING
*      ip_format = 'XLSX'
*    IMPORTING
*      ep_xstring = lv_xstring ).
*
*  " Step 2: Encode the binary data to Base64
*  cl_http_utility=>encode_x_base64(
*    EXPORTING
*      x_content = lv_xstring
*    IMPORTING
*      c_encoded_content = lv_base64 ).
*
*  " Step 3: Set up the response structure for the frontend
*  " You can use a dedicated structure for the download result.
*  result = VALUE #( (
*    %key               = keys[ 1 ]-%key
*    %field-DownloadData = abap_true
*    DownloadData       = lv_base64
*    DownloadMimeType   = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
*    DownloadFilename   = 'PP_Create.xlsx'
*  ) ).


  ENDMETHOD.

ENDCLASS.
