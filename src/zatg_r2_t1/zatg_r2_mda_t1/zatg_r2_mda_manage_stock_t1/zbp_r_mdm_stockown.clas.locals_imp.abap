*&---------------------------------------------------------------------*
*& Enhancement MDM-MDA-E-E0030 - Behavior Implementation               *
*&---------------------------------------------------------------------*
*& Title        :  Assortment & Listing at Brand Level
*& Item Ref     :  MDM-MDA-E-E0030
*& Date         :  27/10/2025
*& Author       :  Ishara Maduranga/TM6753
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*
CLASS lhc_z_r_mdm_stockown DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    TYPES: BEGIN OF lty_excel_data,
             zmathierlevl6 TYPE zmda_stockown-zmathierlevl6,
             zhiertopnode  TYPE zmda_stockown-zhiertopnode,
             zbrandid      TYPE zmda_stockown-zbrandid,
             zvendor       TYPE zmda_stockown-zvendor,
             zz1_stown_plt TYPE zmda_stockown-zz1_stown_plt,
             zbrandtype    TYPE zmda_stockown-zbrandtype,
             zlocation     TYPE zmda_stockown-zlocation,
             zhierlev6desc TYPE char40,
             zbrandname    TYPE char30,
*             zbrandtype    TYPE zmda_stockown-zbrandtype,
*             zlocation     TYPE zmda_stockown-zlocation,
             zvendorname   TYPE char35,
             zcluster      TYPE zmda_stockown-zcluster,
             zfloormap     TYPE zmda_stockown-zfloormap,
             zidentifier   TYPE zmda_stockown-zidentifier,
             zusername     TYPE zmda_stockown-zusername,
             zdate         TYPE zmda_stockown-zdate,
             zvalidfrom    TYPE zmda_stockown-zvalidfrom,
             zvalidto      TYPE zmda_stockown-zvalidto,
             zfunction     TYPE char1,
             zchgdate      TYPE zmda_stockown-zchgdate,
             zchguser      TYPE zmda_stockown-zchguser,
           END OF lty_excel_data.
    TYPES: ltt_excel_data TYPE TABLE OF lty_excel_data,
           lst_excel_data TYPE lty_excel_data.

    TYPES: BEGIN OF lty_error_data,
             line_no       TYPE i,
             zhierlev6desc TYPE string,
             zbrandname    TYPE string,
             zlocation     TYPE string,
             zvendorname   TYPE string,
             zz1_stown_plt TYPE string,
             zcluster      TYPE string,
             zfloormap     TYPE string,
             zfromdate     TYPE string,
             ztodate       TYPE string,
             function      TYPE string,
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
      IMPORTING keys REQUEST requested_authorizations FOR z_r_mdm_stockown RESULT result.
    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys   FOR ACTION z_r_mdm_stockown~loadexcelcontent
      RESULT    result.

    METHODS stockown FOR MODIFY
      IMPORTING keys FOR ACTION z_r_mdm_stockown~stockown.

    METHODS: validate_excel
      IMPORTING it_excel TYPE ltt_excel_data
      EXPORTING et_error TYPE ltt_error_data
                et_valid TYPE ltt_excel_data.

    METHODS: insert_table
      IMPORTING it_excel TYPE ltt_excel_data.

ENDCLASS.

CLASS lhc_z_r_mdm_stockown IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD loadexcelcontent.
    DATA: lt_reported      TYPE RESPONSE FOR REPORTED z_r_mdm_stockown,
          lt_failed        TYPE RESPONSE FOR FAILED z_r_mdm_stockown,
          lt_excel_data    TYPE TABLE OF z_r_mdm_stockown_excel, ""z_r_mdm_stockown,
          lt_excel_data1   TYPE TABLE OF z_r_mdm_stockown,
          lt_valid_data    TYPE ltt_excel_data,
          lt_error         TYPE ltt_error_data,
          lt_headers       TYPE ltt_column_headers,
          ls_excel_result  TYPE ty_excel_result,
          lt_excel_datatmp TYPE TABLE OF z_a_mdm_stockown_excelimport.

    DATA: lv_filename  TYPE string,
          lv_timestamp TYPE string.

    " Extract excel data
*    zcl_ca_extract_excel_data=>readexceldata(
*      EXPORTING
*        iv_ricef_id   = keys[ 1 ]-%param-ricef_id
*        iv_file_id    = keys[ 1 ]-%param-file_id
*        iv_table_type = 'z_r_mdm_stockown_excel'
*        IMPORTING
*        er_excel_data = DATA(lv_data)
*        es_excel_info = DATA(ls_excelinfo)
*    ).
    ""------------------------------------------------------------------------------------
    " Extract excel data
    zcl_ca_extract_excel_data=>readexceldata(
      EXPORTING
        iv_ricef_id   = keys[ 1 ]-%param-ricef_id
        iv_file_id    = keys[ 1 ]-%param-file_id
        iv_table_type = 'Z_A_MDM_STOCKOWN_EXCELIMPORT'
        IMPORTING
        er_excel_data = DATA(lv_data1)
        es_excel_info = DATA(ls_excelinfo1)
    ).

    " Validate file content structure
    IF lv_data1 IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = 'No data found in uploaded file. Please check file format and content.' ) )
      TO lt_reported-z_r_mdm_stockown.
      RETURN.
    ENDIF.

    FIELD-SYMBOLS <lf_t_temp_data1> TYPE STANDARD TABLE.
    ASSIGN lv_data1->* TO <lf_t_temp_data1>.
    lt_excel_datatmp = CORRESPONDING #( <lf_t_temp_data1> ).
    ""--------------------------------------------------------------------------------------

*    " Validate file content structure
*    IF lv_data IS INITIAL.
*      APPEND VALUE #( %msg = new_message_with_text(
*        severity = if_abap_behv_message=>severity-error
*        text = 'No data found in uploaded file. Please check file format and content.' ) )
*      TO lt_reported-z_r_mdm_stockown.
*      RETURN.
*    ENDIF.
*
*    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
*    ASSIGN lv_data->* TO <lf_t_temp_data>.
*    lt_excel_data = CORRESPONDING #( <lf_t_temp_data> ).

    READ TABLE keys INTO DATA(key) INDEX 1.
    IF sy-subrc = 0.
    ENDIF.

*    MOVE-CORRESPONDING lt_excel_data TO lt_excel_data1.
    LOOP AT lt_excel_datatmp ASSIGNING FIELD-SYMBOL(<lf_excel_datatmp>).
      IF <lf_excel_datatmp>-validfrom IS NOT INITIAL.
        DATA(lv_validfromdate) = <lf_excel_datatmp>-validfrom.
        IF lv_validfromdate IS NOT INITIAL.
          DATA(lv_day)   = lv_validfromdate+0(2).
          DATA(lv_month) = lv_validfromdate+3(2).
          DATA(lv_year)  = lv_validfromdate+6(4).
          DATA(lv_len)   = strlen( lv_year ).
          <lf_excel_datatmp>-validfrom = |{ lv_year }{ lv_month }{ lv_day }|.
        ENDIF.
      ENDIF.

      IF <lf_excel_datatmp>-validto IS NOT INITIAL.
        DATA(lv_validtodate) = <lf_excel_datatmp>-validto.
        IF lv_validtodate IS NOT INITIAL.
          DATA(lv_day1)   = lv_validtodate+0(2).
          DATA(lv_month1) = lv_validtodate+3(2).
          DATA(lv_year1)  = lv_validtodate+6(4).
          DATA(lv_len1)   = strlen( lv_year1 ).
          <lf_excel_datatmp>-validto = |{ lv_year1 }{ lv_month1 }{ lv_day1 }|.
        ENDIF.
      ENDIF.
    ENDLOOP.
    UNASSIGN <lf_excel_datatmp>.

    lt_excel_data1 = CORRESPONDING #( lt_excel_datatmp MAPPING hierarchylevel6desc = hierarchylevel6desc brandname = brandname location = location
                                                               vendorname = vendorname stockownershiptype = stockownershiptype clustermapping = clustermapping
                                                               floormapping = floormapping validfrom = validfrom validto = validto function = function ).

    IF lt_excel_data1 IS NOT INITIAL.
      CALL METHOD validate_excel
        EXPORTING
          it_excel = lt_excel_data1
        IMPORTING
          et_error = lt_error
          et_valid = lt_valid_data.

      IF lt_error IS NOT INITIAL.
        " Errors found, generate error Excel

        lv_timestamp = |{ cl_abap_context_info=>get_system_date( ) DATE = USER }{ cl_abap_context_info=>get_system_time( ) TIME = USER }|.
        REPLACE ALL OCCURRENCES OF '-' IN lv_timestamp WITH ''.
        REPLACE ALL OCCURRENCES OF ':' IN lv_timestamp WITH ''.
        lv_filename = |Error_Information_{ lv_timestamp }.xlsx|.

        " Define column headers matching FSD template order (8 columns total)
        lt_headers = VALUE #(
          ( column = 1 header = 'Line Id')
          ( column = 2 header = 'Material Hierarchy Level 6 Description' )
          ( column = 3 header = 'Brand Name' )
          ( column = 4 header = 'Location' )
          ( column = 5 header = 'Vendor Name' )
          ( column = 6 header = 'Stock Ownership Type' )
          ( column = 7 header = 'Cluster Mapping' )
          ( column = 8 header = 'Floor Mapping')
          ( column = 9 header = 'Valid From Date' )
          ( column = 10 header = 'Valid To Date')
          ( column = 11 header = 'Function')
        ).

        " Create Excel using custom generator
        ls_excel_result = zcl_ca_excel_generator=>create_excel_from_table(
          iv_filename   = lv_filename
          it_data       = lt_error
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

        RETURN.
      ELSE.
        " No errors, proceed to insert table ZMDM_STOCKOWN
        CALL METHOD insert_table
          EXPORTING
            it_excel = lt_valid_data.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD stockown.
  ENDMETHOD.

  METHOD validate_excel.
    DATA: lt_import_data     TYPE ltt_excel_data,
          lt_import_data_tmp TYPE ltt_excel_data,
          ls_import_data_tmp TYPE lst_excel_data,
          lt_error           TYPE ltt_error_data,
          ls_error           TYPE lst_error_data,
          lv_sap_date        TYPE sy-datum.

    "Assign input data to local table
    lt_import_data = it_excel.
    lt_import_data_tmp = it_excel.
    CLEAR lt_import_data_tmp.

    " Convert relevant fields to upper case
    LOOP AT lt_import_data ASSIGNING FIELD-SYMBOL(<lf_import_data>).
      TRANSLATE <lf_import_data>-zhierlev6desc TO UPPER CASE.
      TRANSLATE <lf_import_data>-zbrandname TO UPPER CASE.
      TRANSLATE <lf_import_data>-zvendorname TO UPPER CASE.
      TRANSLATE <lf_import_data>-zz1_stown_plt TO UPPER CASE.
    ENDLOOP."

    " Fetch hierarchy data for validation
    SELECT *
      FROM z_i_mdm_stockown_hiervalid
      FOR ALL ENTRIES IN @lt_import_data
      WHERE ltext = @lt_import_data-zhierlev6desc
      INTO TABLE @DATA(lt_hirerachy_data).

    " Fetch hierarchy Node data for validation
    SELECT *
      FROM z_i_mdm_stockown_hiernode
      FOR ALL ENTRIES IN @lt_hirerachy_data
      WHERE hierid = @lt_hirerachy_data-hierid AND
            ltext = @lt_hirerachy_data-ltext
      INTO TABLE @DATA(lt_hierarchy_node_data).

    " Fetch location data for validation
    SELECT *
      FROM i_plant
      FOR ALL ENTRIES IN @lt_import_data
      WHERE plant = @lt_import_data-zlocation
      INTO TABLE @DATA(lt_location_data).

    " Fetch brand data for validation
    SELECT *
      FROM z_i_mdm_stockown_brand
      FOR ALL ENTRIES IN @lt_import_data
      WHERE brandname = @lt_import_data-zbrandname
      INTO TABLE @DATA(lt_brand_data).

    " Fetch vendor data for validation
    SELECT *
      FROM z_i_mda_matassort_venname
      FOR ALL ENTRIES IN @lt_import_data
      WHERE vendorname = @lt_import_data-zvendorname AND
            vendorname <> ''
      INTO TABLE @DATA(lt_vendor_data).

    " Fetch stock ownership type data for validation
    SELECT *
      FROM z_i_mdm_stockown_marc
      FOR ALL ENTRIES IN @lt_import_data
      WHERE werks = @lt_import_data-zlocation
      INTO TABLE @DATA(lt_stown_type_data).


    " Validate and add relevant id's each row and collect errors
    LOOP AT lt_import_data ASSIGNING FIELD-SYMBOL(<lf_import_valid>).
      DATA(lv_tabix) = sy-tabix.
      CLEAR: ls_error.

      "validate one function at a time
      IF lv_tabix = 1.
        ""Get first material
        DATA(lv_first_material) = COND matnr( WHEN lines( lt_import_data ) > 0
                                              THEN lt_import_data[ 1 ]-zfunction ).

        " Check if all materials match the first one
        DATA(lv_all_same) = REDUCE abap_bool( INIT result = abap_true
                                       FOR ls_row IN lt_import_data
                                       NEXT result = COND #( WHEN result = abap_true AND
                                                                 ls_row-zfunction = lv_first_material
                                                            THEN abap_true
                                                            ELSE abap_false ) ).

        IF lv_all_same = abap_true.
          "'All functions in the excel are the same:'
        ELSE.
          IF ls_error-line_no IS NOT INITIAL.
          ELSE.
            ls_error-line_no = lv_tabix.
          ENDIF.
          ls_error-function = |Multiple functions not allowed in single document| .
        ENDIF.
      ENDIF.

      "Validate function field
      IF <lf_import_valid>-zfunction IS INITIAL.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-function = |Function is mandatory (I - Insert, U - Update, D - Delete| .
      ENDIF.

*      ls_error-line_no = lv_tabix.
      " Validate Hierarchy Level 6 Description
      IF <lf_import_valid>-zhierlev6desc IS NOT INITIAL.
        READ TABLE lt_hirerachy_data INTO DATA(ls_hierarchy_data) WITH KEY ltext = <lf_import_valid>-zhierlev6desc.
        IF sy-subrc = 0.
          <lf_import_valid>-zmathierlevl6 = ls_hierarchy_data-node.
        ELSE.
          IF ls_error-line_no IS NOT INITIAL.
          ELSE.
            ls_error-line_no = lv_tabix.
          ENDIF.
          ls_error-zhierlev6desc = |Incorrect hierarchy level 6 description -  { <lf_import_valid>-zhierlev6desc } | .
        ENDIF.
      ELSE.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-zhierlev6desc = |Hierarchy Level 6 Description is mandatory| .
      ENDIF.

      "Fill Hierarchy Top Node
      IF <lf_import_valid>-zmathierlevl6 IS NOT INITIAL.
        READ TABLE lt_hierarchy_node_data INTO DATA(ls_hierarchy_node_data) WITH KEY node = <lf_import_valid>-zmathierlevl6.
        IF sy-subrc = 0.
          <lf_import_valid>-zhiertopnode = ls_hierarchy_node_data-hierid.
        ENDIF.
      ENDIF.

      " Validate Location"
      IF <lf_import_valid>-zlocation IS NOT INITIAL.
        READ TABLE lt_location_data INTO DATA(ls_location_data) WITH KEY plant = <lf_import_valid>-zlocation .
        IF sy-subrc = 0.
          "valid location
        ELSE.
          IF ls_error-line_no IS NOT INITIAL.
          ELSE.
            ls_error-line_no = lv_tabix.
          ENDIF.
          ls_error-zlocation = |Incorrect Location - { <lf_import_valid>-zlocation } | .
        ENDIF.
      ENDIF.

      " Validate Brand Name
      READ TABLE lt_brand_data INTO DATA(ls_brand_data) WITH KEY brandname = <lf_import_valid>-zbrandname.
      IF sy-subrc = 0.
        <lf_import_valid>-zbrandid = ls_brand_data-brand.
        <lf_import_valid>-zbrandtype = ls_brand_data-brandtype.
      ELSE.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-zbrandname = |Incorrect Brand Description  - { <lf_import_valid>-zbrandname } | .
      ENDIF.

      " Validate Vendor Name
      READ TABLE lt_vendor_data INTO DATA(ls_vendor_data) WITH KEY vendorname = <lf_import_valid>-zvendorname.
      IF sy-subrc = 0.
        <lf_import_valid>-zvendor = ls_vendor_data-supplier.
      ELSE.
        IF ls_error-zvendorname IS NOT INITIAL.
          IF ls_error-line_no IS NOT INITIAL.
          ELSE.
            ls_error-line_no = lv_tabix.
          ENDIF.
          ls_error-zvendorname = |Incorrect Vendor Description - { <lf_import_valid>-zvendorname } | .
        ENDIF.
      ENDIF.

      " Validate Stock Ownership Type
      IF <lf_import_valid>-zz1_stown_plt IS NOT INITIAL.
      ELSE.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-zz1_stown_plt = |Stock Ownership Type is mandatory| .
      ENDIF.

      "Validate cluster mapping
      IF <lf_import_valid>-zcluster IS INITIAL.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-zcluster = |Cluster Mapping is mandatory| .
      ENDIF.

      "Validate floor mapping
      IF <lf_import_valid>-zfloormap IS INITIAL.
        IF ls_error-line_no IS NOT INITIAL.
        ELSE.
          ls_error-line_no = lv_tabix.
        ENDIF.
        ls_error-zfloormap = |Floor Mapping is mandatory| .
      ENDIF.

      "Validate valid from date
      IF <lf_import_valid>-zvalidfrom = ''.

      ELSE.
        DATA(lv_validfromdate) = <lf_import_valid>-zvalidfrom.

        IF lv_validfromdate IS NOT INITIAL.
          DATA(lv_day) = lv_validfromdate+0(2).
          DATA(lv_month) = lv_validfromdate+2(2).
          DATA(lv_year) = lv_validfromdate+4(4).
          DATA(lv_len) = strlen( lv_year ).

          IF lv_len = 4.
            lv_sap_date = |{ lv_year }{ lv_month }{ lv_day }|.
          ELSE.
            IF ls_error-line_no IS NOT INITIAL.
            ELSE.
              ls_error-line_no = lv_tabix.
            ENDIF.
            ls_error-zfromdate = |Invalid date format. Please use DD.MM.YYYY| .
          ENDIF.
        ENDIF.
      ENDIF.

      "Validate valid to date
      IF <lf_import_valid>-zvalidto = ''.

      ELSE.
        DATA(lv_validtodate) = <lf_import_valid>-zvalidto.

        IF lv_validfromdate IS NOT INITIAL.
          DATA(lv_day1) = lv_validtodate+0(2).
          DATA(lv_month1) = lv_validtodate+2(2).
          DATA(lv_year1) = lv_validtodate+4(4).
          DATA(lv_len1) = strlen( lv_year1 ).

          IF lv_len = 4.
            lv_sap_date = |{ lv_year1 }{ lv_month1 }{ lv_day1 }|.
          ELSE.
            IF ls_error-line_no IS NOT INITIAL.
            ELSE.
              ls_error-line_no = lv_tabix.
            ENDIF.
            ls_error-ztodate = |Invalid date format. Please use DD.MM.YYYY| .
          ENDIF.
        ENDIF.
      ENDIF.


      IF ls_error IS NOT INITIAL.
        APPEND ls_error TO lt_error.
      ENDIF.

    ENDLOOP.

    " Replace your nested loops with this single statement:
    IF lt_hirerachy_data IS NOT INITIAL.
      lt_import_data_tmp = VALUE #( FOR ls_import_data1 IN lt_import_data
                                    FOR ls_hiredata IN lt_hirerachy_data
                                    WHERE ( ltext = ls_import_data1-zhierlev6desc )
                                   ( zmathierlevl6 = ls_hiredata-node
                                     zhierlev6desc = ls_hiredata-ltext
                                     zhiertopnode  = ls_hiredata-hierid
                                     zbrandid      = ls_import_data1-zbrandid
                                     zbrandname    = ls_import_data1-zbrandname
                                     zbrandtype    = ls_import_data1-zbrandtype
                                     zlocation     = ls_import_data1-zlocation
                                     zvendor       = ls_import_data1-zvendor
                                     zvendorname   = ls_import_data1-zvendorname
                                     zz1_stown_plt = ls_import_data1-zz1_stown_plt
                                     zcluster      = ls_import_data1-zcluster
                                     zfloormap     = ls_import_data1-zfloormap
                                     zvalidfrom    = ls_import_data1-zvalidfrom
                                     zvalidto      = ls_import_data1-zvalidto
                                     zfunction     = ls_import_data1-zfunction
                                      ) ).
    ENDIF.

*    lt_import_data_tmp = CORRESPONDING #( lt_hirerachy_data MAPPING zmathierlevl6 = Node zhierlev6desc = Ltext zhiertopnode = HierId ).
*    DATA(lt_import_data_tmp2) = lt_import_data_tmp.
*    CLEAR lt_import_data_tmp2.

*    LOOP AT lt_import_data INTO DATA(ls_import_data1).
*      LOOP AT lt_hirerachy_data INTO DATA(ls_hiredata).
*        CLEAR ls_import_data_tmp.
*        ls_import_data_tmp-zmathierlevl6 = ls_hiredata-Node.
*        ls_import_data_tmp-zhierlev6desc = ls_hiredata-Ltext.
*        ls_import_data_tmp-zhiertopnode  = ls_hiredata-HierId.
*        ls_import_data_tmp-zbrandid      = ls_import_data1-zbrandid.
*
*        ls_import_data_tmp-zbrandname    = ls_import_data1-zbrandname.
*        ls_import_data_tmp-zbrandtype    = ls_import_data1-zbrandtype.
*        ls_import_data_tmp-zlocation     = ls_import_data1-zlocation.
*        ls_import_data_tmp-zvendor       = ls_import_data1-zvendor.
*        ls_import_data_tmp-zvendorname   = ls_import_data1-zvendorname.
*        ls_import_data_tmp-zz1_stown_plt = ls_import_data1-zz1_stown_plt.
*        ls_import_data_tmp-zcluster      = ls_import_data1-zcluster.
*        ls_import_data_tmp-zfloormap     = ls_import_data1-zfloormap.
*
*        APPEND ls_import_data_tmp TO lt_import_data_tmp.
*      ENDLOOP.
*      CLEAR: ls_import_data1,   ls.
*    ENDLOOP.

*    LOOP AT lt_import_data_tmp ASSIGNING FIELD-SYMBOL(<lf_import_data_tmp>).
*      READ TABLE lt_import_data INTO DATA(ls_import_data) WITH KEY zhierlev6desc = <lf_import_data_tmp>-zhierlev6desc.
*      IF sy-subrc = 0.
**        <lf_import_data_tmp>-zmathierlevl6 = ls_import_data-zmathierlevl6.
**        <lf_import_data_tmp>-zhierlev6desc = ls_import_data-zhierlev6desc.
**        <lf_import_data_tmp>-zhiertopnode  = ls_import_data-zhiertopnode.
*        <lf_import_data_tmp>-zbrandid      = ls_import_data-zbrandid.
*        <lf_import_data_tmp>-zbrandname    = ls_import_data-zbrandname.
*        <lf_import_data_tmp>-zbrandtype    = ls_import_data-zbrandtype.
*        <lf_import_data_tmp>-zlocation     = ls_import_data-zlocation.
*        <lf_import_data_tmp>-zvendor       = ls_import_data-zvendor.
*        <lf_import_data_tmp>-zvendorname   = ls_import_data-zvendorname.
*        <lf_import_data_tmp>-zz1_stown_plt = ls_import_data-zz1_stown_plt.
*        <lf_import_data_tmp>-zcluster      = ls_import_data-zcluster.
*        <lf_import_data_tmp>-zfloormap     = ls_import_data-zfloormap.
*      ENDIF.
*    ENDLOOP..
*    UNASSIGN <lf_import_data_tmp>.

    " Create final table using modern syntax
*    lt_import_data_tmp2 = VALUE #( FOR ls_t1 IN lt_import_data
*                                  FOR ls_t2 IN lt_hirerachy_data
*                         WHERE ( ltext = ls_t1-zhierlev6desc )
*                         (
*                           zmathierlevl6 = ls_t1-zmathierlevl6
*                           zhierlev6desc = ls_t1-zhierlev6desc
*                           zhiertopnode  = ls_t1-zhiertopnode
*                           zbrandid      = ls_t1-zbrandid
*                           zbrandname    = ls_t1-zbrandname
*                           zbrandtype    = ls_t1-zbrandtype
*                           zlocation     = ls_t1-zlocation
*                           zvendor       = ls_t1-zvendor
*                           zvendorname   = ls_t1-zvendorname
*                           zz1_stown_plt = ls_t1-zz1_stown_plt
*                           zcluster      = ls_t1-zcluster
*                           zfloormap     = ls_t1-zfloormap
*                           ) ).
*
*    CLEAR lt_import_data_tmp.

    "return error table
    IF lt_error IS NOT INITIAL.
      et_error = lt_error.
    ENDIF.

    "return valid data table"
    CLEAR lt_import_data.
    lt_import_data = lt_import_data_tmp.
    et_valid = lt_import_data.

  ENDMETHOD.

  METHOD insert_table.
    DATA lt_create_records   TYPE TABLE FOR CREATE z_r_mdm_stockown.
    DATA lt_update_records   TYPE TABLE FOR UPDATE z_r_mdm_stockown.
*    DATA lt_delete_records   TYPE TABLE FOR DELETE z_r_mdm_stockown.
    DATA lt_delete_records   TYPE TABLE FOR UPDATE z_r_mdm_stockown.
    DATA lt_mapped_info      TYPE RESPONSE FOR MAPPED z_r_mdm_stockown.
    DATA lt_reported         TYPE RESPONSE FOR REPORTED z_r_mdm_stockown.
    DATA lt_failed           TYPE RESPONSE FOR FAILED z_r_mdm_stockown.

    READ TABLE it_excel INTO DATA(ls_valid_datatmp) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_function) = ls_valid_datatmp-zfunction.
    ENDIF.

    IF  lv_function = 'I'.
      LOOP AT it_excel INTO DATA(ls_valid_data).
        "begin of code TM6701
        IF ls_valid_data-zvalidfrom = ''.
          ls_valid_data-zvalidfrom = cl_abap_context_info=>get_system_date( ).
        ENDIF.
        "end of code TM6701
        " Map to CDS entity structure
        APPEND VALUE #( %cid = |CID_{ sy-tabix }|
                       %data-hierarchylevel6code = ls_valid_data-zmathierlevl6
                       %data-hierarchytopnode = ls_valid_data-zhiertopnode
                       %data-brandid = ls_valid_data-zbrandid
                       %data-vendornumber = |{ ls_valid_data-zvendor ALPHA = OUT }|
                       %data-stockownershiptype = ls_valid_data-zz1_stown_plt

                       %data-hierarchylevel6desc = ls_valid_data-zhierlev6desc
                       %data-brandname = ls_valid_data-zbrandname
                       %data-brandtype = ls_valid_data-zbrandtype
                       %data-location = ls_valid_data-zlocation

                       %data-vendorname = ls_valid_data-zvendorname

                       %data-clustermapping = ls_valid_data-zcluster
                       %data-floormapping = ls_valid_data-zfloormap
                       %data-rowidentifier = lv_function
                       %data-userid = sy-uname
                       %data-createddate = sy-datum
                       %data-validfrom = ls_valid_data-zvalidfrom
                       %data-validto = '99991231' ""ls_valid_data-zvalidto
                       %data-changeddate = ''
                       %data-changeduser = '' ""ls_valid_data-zvalidto
                     ) TO lt_create_records.
      ENDLOOP.

      IF lt_create_records IS NOT INITIAL.

        MODIFY ENTITIES OF z_r_mdm_stockown IN LOCAL MODE
          ENTITY z_r_mdm_stockown
          CREATE FIELDS ( hierarchylevel6code
                          hierarchytopnode
                          brandid
                          vendornumber
                          stockownershiptype
                          hierarchylevel6desc
                          brandname
                          brandtype
                          location
                          vendorname
                          clustermapping
                          floormapping
                          rowidentifier
                          userid
                          createddate
                          validfrom
                          validto
                          ChangedDate
                          ChangedUser )
          WITH lt_create_records
          MAPPED lt_mapped_info
          REPORTED lt_reported
          FAILED lt_failed.

        " Check for creation success
        IF lt_failed IS INITIAL.
          DATA(lv_success_count) = lines( lt_create_records ).
          APPEND VALUE #( %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text = 'File upload is successful, and ZMDA_STOCKOWN is updated.' ) )
          TO lt_reported-z_r_mdm_stockown.
        ELSE.
          " Handle creation failures
          LOOP AT lt_failed-z_r_mdm_stockown INTO DATA(ls_failed).
            APPEND VALUE #( %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Failed to create record: Backend Error { ls_failed-%key-hierarchytopnode }| ) )
            TO lt_reported-z_r_mdm_stockown.
          ENDLOOP.
        ENDIF.
      ENDIF.

    ELSEIF lv_function = 'U'.

      DATA: lt_keys TYPE TABLE FOR READ IMPORT z_r_mdm_stockown.


      LOOP AT it_excel INTO DATA(ls_valid_updatedata).
        IF ls_valid_updatedata-zvalidto = ''.
          ls_valid_updatedata-zvalidto = '99991231'.
        ENDIF.

        DATA:ls_mda_stockown TYPE ZMDA_STOCKOWN.
        ls_mda_stockown-zvalidto = ls_valid_updatedata-zvalidfrom - 1.
        ls_mda_stockown-zmathierlevl6 = ls_valid_updatedata-zmathierlevl6.
        ls_mda_stockown-zbrandid = ls_valid_updatedata-zbrandid.
        ls_mda_stockown-zlocation = ls_valid_updatedata-zlocation.

        modify ZMDA_STOCKOWN FROM @ls_mda_stockown.

        " Map to CDS entity structure
        APPEND VALUE #(
                       %key-hierarchylevel6code = ls_valid_updatedata-zmathierlevl6
                       %key-hierarchytopnode    = ls_valid_updatedata-zhiertopnode
                       %key-brandid             = ls_valid_updatedata-zbrandid
                       %key-vendornumber        = |{ ls_valid_updatedata-zvendor ALPHA = OUT }|
                       %key-stockownershiptype  = to_upper( ls_valid_updatedata-zz1_stown_plt )
                       %key-location            =  ls_valid_updatedata-zlocation
                       %key-brandtype           = ls_valid_updatedata-zbrandtype

                       rowidentifier = lv_function
                       validfrom = ls_valid_updatedata-zvalidfrom
                       validto = ls_valid_updatedata-zvalidto
                       changeddate = sy-datum
                       changeduser = sy-uname
                     ) TO lt_update_records.

        ""------------------------------------------------Debugging purpose - need to remove later
*        lt_keys = VALUE #(
*          ( %key-HierarchyLevel6Code = ls_valid_updatedata-zmathierlevl6
*           %key-HierarchyTopNode    = ls_valid_updatedata-zhiertopnode
*           %key-BrandID             = ls_valid_updatedata-zbrandid
*           %key-VendorNumber        = |{ ls_valid_updatedata-zvendor ALPHA = OUT }|
*           %key-StockOwnershipType  = to_upper( ls_valid_updatedata-zz1_stown_plt )  )
*          ).
*
*        " First READ to verify record exists
*        READ ENTITIES OF z_r_mdm_stockown IN LOCAL MODE
*          ENTITY z_r_mdm_stockown
*          ALL FIELDS WITH lt_keys
*          RESULT DATA(lt_read_result)
*          FAILED DATA(lt_read_failed).
*
*        ""check key field only for debugging purpose - need to remove later
*        SELECT * FROM zmda_stockown
*        WHERE zmathierlevl6 = @ls_valid_updatedata-zmathierlevl6
*          AND zhiertopnode = @ls_valid_updatedata-zhiertopnode
*          AND zbrandid = @ls_valid_updatedata-zbrandid
*          AND zvendor = @ls_valid_updatedata-zvendor
*          AND zz1_stown_plt = @ls_valid_updatedata-zz1_stown_plt
*          INTO TABLE @DATA(lt_exist_check).
        ""------------------------------------------------Debugging purpose - need to remove later

      ENDLOOP.

*      SORT lt_update_records ASCENDING BY %tky-HierarchyLevel6Code %tky-HierarchyTopNode %tky-BrandID %tky-VendorNumber %tky-StockOwnershipType.

      IF lt_update_records IS NOT INITIAL.

        MODIFY ENTITIES OF z_r_mdm_stockown IN LOCAL MODE
         ENTITY z_r_mdm_stockown
         UPDATE FIELDS ( rowidentifier validfrom validto ChangedDate ChangedUser )
         WITH lt_update_records
         REPORTED lt_reported
         FAILED lt_failed.

        " Check for creation success
        IF lt_failed IS INITIAL.
          DATA(lv_success_countup) = lines( lt_create_records ).
          APPEND VALUE #( %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text = 'File upload is successful, and ZMDA_STOCKOWN is updated.' ) )
          TO lt_reported-z_r_mdm_stockown.
        ELSE.
          " Handle creation failures
          LOOP AT lt_failed-z_r_mdm_stockown INTO DATA(ls_failedup).
            APPEND VALUE #( %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Failed to create record: Backend Error { ls_failed-%key-hierarchytopnode }| ) )
            TO lt_reported-z_r_mdm_stockown.
          ENDLOOP.
        ENDIF.
      ENDIF.

    ELSEIF lv_function = 'D'.

*        IF ls_valid_data-zchgdate = ''.
*          ls_valid_data-zchgdate = cl_abap_context_info=>get_system_date( ).
*        ENDIF.

      LOOP AT it_excel INTO DATA(ls_valid_deletedata).
        " Map to CDS entity structure
        APPEND VALUE #(
                       %key-hierarchylevel6code = ls_valid_deletedata-zmathierlevl6
                       %key-hierarchytopnode    = ls_valid_deletedata-zhiertopnode
                       %key-brandid             = ls_valid_deletedata-zbrandid
                       %key-vendornumber        = |{ ls_valid_deletedata-zvendor ALPHA = OUT }|
                       %key-stockownershiptype  = to_upper( ls_valid_deletedata-zz1_stown_plt )
                       %key-location            =  ls_valid_deletedata-zlocation
                       %key-brandtype           = ls_valid_deletedata-zbrandtype

                       rowidentifier = lv_function
                       validfrom = ls_valid_deletedata-zvalidfrom
                       validto = ls_valid_deletedata-zvalidto
                       changeddate = sy-datum
                       changeduser = sy-uname
                     ) TO lt_delete_records.
      ENDLOOP.

      IF lt_delete_records IS NOT INITIAL.

        MODIFY ENTITIES OF z_r_mdm_stockown IN LOCAL MODE
         ENTITY z_r_mdm_stockown
         UPDATE FIELDS ( rowidentifier validfrom validto ChangedDate ChangedUser )
         WITH lt_delete_records
         REPORTED lt_reported
         FAILED lt_failed.

*        MODIFY ENTITIES OF z_r_mdm_stockown IN LOCAL MODE
*          ENTITY z_r_mdm_stockown
*          DELETE FROM lt_delete_records
*          MAPPED lt_mapped_info
*          REPORTED lt_reported
*          FAILED lt_failed.

        " Check for creation success
        IF lt_failed IS INITIAL.
          DATA(lv_success_countde) = lines( lt_create_records ).
          APPEND VALUE #( %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-success
            text = 'File upload is successful, and ZMDA_STOCKOWN is updated.' ) )
          TO lt_reported-z_r_mdm_stockown.
        ELSE.
          " Handle creation failures
          LOOP AT lt_failed-z_r_mdm_stockown INTO DATA(ls_failedde).
            APPEND VALUE #( %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Failed to create record: Backend Error { ls_failed-%key-hierarchytopnode }| ) )
            TO lt_reported-z_r_mdm_stockown.
          ENDLOOP.
        ENDIF.
      ENDIF.

    ENDIF.

  ENDMETHOD.

ENDCLASS.
