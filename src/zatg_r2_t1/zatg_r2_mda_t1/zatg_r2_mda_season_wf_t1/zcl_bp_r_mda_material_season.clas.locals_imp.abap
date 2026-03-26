CLASS lhc_materialseason DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF gc_mda_w0001_col_headers,
        row_id         TYPE string VALUE 'ROW ID',
        old_material   TYPE string VALUE 'OLD MAT',
        old_reqsegment TYPE string VALUE 'OLD REQ SEG',
        old_season     TYPE string VALUE 'OLD SEASON',
        old_year       TYPE string VALUE 'OLD YEAR',
        old_collection TYPE string VALUE 'OLD COLLECT',
        old_theme      TYPE string VALUE 'OLD THEME',
        new_material   TYPE string VALUE 'NEW MAT',
        new_reqsegment TYPE string VALUE 'NEW REQ SEG',
        new_season     TYPE string VALUE 'NEW SEASON',
        new_year       TYPE string VALUE 'NEW YEAR',
        new_collection TYPE string VALUE 'NEW COLLECT',
        new_theme      TYPE string VALUE 'NEW THEME',
        error_message  TYPE string VALUE 'ERROR MESSAGE',
      END OF gc_mda_w0001_col_headers .

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR materialseason RESULT result.


    METHODS processexcel FOR MODIFY
      IMPORTING keys FOR ACTION materialseason~processexcel RESULT result.


    METHODS createentries
      IMPORTING it_create        TYPE zcl_bp_r_mda_material_season=>gtt_season
                iv_department    TYPE string
      EXPORTING et_error         TYPE ANY TABLE
      RETURNING VALUE(rv_failed) TYPE abap_bool.
    .

ENDCLASS.

CLASS lhc_materialseason IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.


  METHOD processexcel.

    TYPES: BEGIN OF lty_segment_mapping,
             dept_key  TYPE zseasdept,
             sgt_value TYPE zfshsgtold,
           END OF lty_segment_mapping,

           ltt_sgt_mapping TYPE STANDARD TABLE OF lty_segment_mapping WITH KEY dept_key sgt_value.



    DATA: ls_error_log TYPE z_a_mda_materialseasonerror .
    DATA: lt_error_log TYPE STANDARD TABLE OF z_a_mda_materialseasonerror  WITH EMPTY KEY.
    DATA: lt_data TYPE STANDARD TABLE OF z_a_mda_materialseasontemplate WITH EMPTY KEY.
    DATA: lt_create TYPE STANDARD TABLE OF z_r_mda_material_season  WITH EMPTY KEY.
    DATA: lv_material TYPE c LENGTH 18.
    DATA: lv_message_text TYPE string.
    DATA: lv_isvalid TYPE abap_bool VALUE abap_true.
    DATA: lr_dept TYPE RANGE OF zseasdept.
    DATA lt_sgt_mapping TYPE ltt_sgt_mapping.


    SELECT SINGLE FROM zca_parameter FIELDS prop_name1,  prop_name2, prop_name3, property_val1 ,  property_val2, property_val3  WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND action_code = 'DEPARTMENT' INTO @DATA(ls_dept_mapping).

    IF sy-subrc = 0.
      lr_dept = VALUE #( ( sign = 'I' option = 'EQ' low = ls_dept_mapping-property_val1 ) ( sign = 'I' option = 'EQ' low = ls_dept_mapping-property_val2 ) ( sign = 'I' option = 'EQ' low = ls_dept_mapping-property_val3 ) ).
      lt_sgt_mapping = VALUE #( ( dept_key = ls_dept_mapping-prop_name1 sgt_value = 'ATI' ) ( dept_key = ls_dept_mapping-prop_name2 sgt_value = 'OUN' ) ( dept_key = ls_dept_mapping-prop_name3 sgt_value = 'BTY' ) ).
    ENDIF.

    IF keys[ 1 ]-%param-fileid IS INITIAL AND keys[ 1 ]-%param-department NOT IN lr_dept.
      lv_message_text = TEXT-010. "Invalid Department or FileId. Please check and try again.
      failed-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid ) ).
      reported-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_message_text ) ) ).
      RETURN.
    ENDIF.

    READ ENTITIES OF z_r_ca_file_upload
    ENTITY file
    ALL FIELDS WITH VALUE #( ( %key = VALUE #( fileid = keys[ 1 ]-%param-fileid ricefid = zcl_atg_mdm_constants=>gc_mda_w0001 ) ) )
    RESULT DATA(lt_file).

    LOOP AT lt_file INTO DATA(ls_file).
      zcl_ca_extract_excel_data=>readexceldata( EXPORTING iv_ricef_id   = ls_file-ricefid
                                                          iv_file_id    = ls_file-fileid
                                                          iv_table_type = 'Z_A_MDA_MaterialSeasonTemplate'
                                                IMPORTING er_excel_data = DATA(lr_data)
                                                      es_excel_info = DATA(ls_excelinfo) ).


      FIELD-SYMBOLS: <lf_t_temp_data> TYPE STANDARD TABLE.
      ASSIGN lr_data->* TO <lf_t_temp_data>.

      lt_data = CORRESPONDING #( <lf_t_temp_data> ).

      IF lines( lt_data ) = 1 OR lines( lt_data ) = 0.
        lv_message_text = TEXT-004. "No data found in the uploaded file. Please check the file and try again.
        failed-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid ) ).
        reported-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_message_text ) ) ).
        RETURN.
      ENDIF.

      DATA: lt_errors TYPE STANDARD TABLE OF string.
      LOOP AT lt_data FROM 2 INTO DATA(ls_data).
        IF sy-tabix = 1.
          CONTINUE.
        ENDIF.

        DATA(lv_tabix) = sy-tabix.

        CLEAR: lt_errors.
        CLEAR: ls_error_log.
        lv_isvalid = abap_true.

        IF ls_data-new_material IS NOT INITIAL AND ls_data-old_material IS NOT INITIAL AND ls_data-new_material <> ls_data-old_material.
          MESSAGE e058(zatg_mdm) INTO lv_message_text.
          APPEND lv_message_text TO lt_errors.
        ENDIF.

        "Start- validate old material season from excel
        IF ls_data-old_material IS NOT INITIAL AND ls_data-old_collection IS NOT INITIAL AND ls_data-old_reqsegment IS NOT INITIAL AND ls_data-old_season IS NOT INITIAL AND
           ls_data-old_theme IS NOT INITIAL AND ls_data-old_year IS NOT INITIAL.


*          APPEND '"Old" Material Season requirement segmnt fields cannot be blank' TO lt_errors.
*          lv_isvalid = abap_false.



          IF lv_isvalid = abap_true.
            lv_material =  |{ ls_data-old_material ALPHA = IN }|.

            SELECT * FROM i_product WHERE product = @lv_material INTO TABLE @DATA(lt_material).
            IF sy-subrc <> 0.
              lv_isvalid = abap_false.
              MESSAGE e059(zatg_mdm) INTO lv_message_text.
              APPEND lv_message_text TO lt_errors.

            ENDIF..
          ENDIF.

          " Master data check for old season, year, collection and theme
          SELECT *
          FROM z_i_seasons
          WHERE fshseason  = @ls_data-old_season
          INTO TABLE @DATA(lt_seasons).

          IF sy-subrc <> 0.
            lv_isvalid = abap_false.
            MESSAGE e060(zatg_mdm) INTO lv_message_text.
            APPEND lv_message_text TO lt_errors.
          ELSE.

            SELECT *
            FROM z_i_seasons
            WHERE fshseason  = @ls_data-old_season AND
                  fshseasonyear  = @ls_data-old_year
            INTO TABLE @lt_seasons.

            IF sy-subrc <> 0 .
              lv_isvalid = abap_false.
              MESSAGE e061(zatg_mdm) INTO lv_message_text.
              APPEND lv_message_text TO lt_errors.
            ENDIF.

          ENDIF.

          SELECT *
          FROM z_i_collections
          WHERE
                fshcollection = @ls_data-old_collection
          INTO TABLE @DATA(lt_collection).

          IF sy-subrc <> 0.
            lv_isvalid = abap_false.
            MESSAGE e062(zatg_mdm) INTO lv_message_text.
            APPEND lv_message_text TO lt_errors.
          ENDIF.

*        SELECT *
*        FROM z_i_themes
*        WHERE fshtheme = @ls_data-old_theme
*        INTO TABLE @DATA(lt_themes).
*
*        IF sy-subrc <> 0.
*          lv_isvalid = abap_false.
*          MESSAGE e063(zatg_mdm) INTO lv_message_text.
*          APPEND lv_message_text TO lt_errors.
*        ENDIF.

          IF lv_isvalid = abap_true.

            SELECT *
            FROM z_i_collections
            WHERE fshseason  = @ls_data-old_season AND
                  fshseasonyear  = @ls_data-old_year AND
                  fshcollection = @ls_data-old_collection
            INTO TABLE @lt_collection.

            IF sy-subrc <> 0.
              lv_isvalid = abap_false.
              MESSAGE e062(zatg_mdm) INTO lv_message_text.
              APPEND TEXT-002 TO lt_errors.
            ENDIF.

          ENDIF.

          IF lv_isvalid = abap_true.

            IF ls_data-old_theme IS NOT INITIAL.

              SELECT *
              FROM z_i_themes
              WHERE fshtheme = @ls_data-old_theme
              INTO TABLE @DATA(lt_themes).

              IF sy-subrc <> 0.
                lv_isvalid = abap_false.
                MESSAGE e063(zatg_mdm) INTO lv_message_text.
                APPEND lv_message_text TO lt_errors.
              ENDIF.

              IF lv_isvalid = abap_true.

                SELECT *
                FROM z_i_themes
                WHERE fshseason  = @ls_data-old_season AND
                      fshseasonyear  = @ls_data-old_year AND
                      fshcollection = @ls_data-old_collection AND
                      fshtheme = @ls_data-old_theme
                INTO TABLE @lt_themes.

                IF sy-subrc <> 0 .
                  lv_isvalid = abap_false.
                  APPEND TEXT-005 TO lt_errors. "Old Season/Year/Collection/Theme combination doesnt exist in Master Data
                ENDIF.

              ENDIF.

              IF lv_isvalid = abap_true.

                " Check if old season, year, collection and theme exists for the material in productseasons table
                SELECT *
                FROM z_i_productseasons
                WHERE product = @lv_material AND
                      productseason  = @ls_data-old_season AND
                      productseasonyear  = @ls_data-old_year AND
                      productcollection = @ls_data-old_collection AND
                      producttheme = @ls_data-old_theme
                INTO TABLE @DATA(lt_productseasons_old).

                IF sy-subrc = 0.
                  lv_isvalid = abap_false.
                  MESSAGE e068(zatg_mdm) INTO lv_message_text.
                  APPEND lv_message_text TO lt_errors.
                ENDIF.

              ENDIF.

            ELSE.
              " Check if old season, year, collection exists for the material in productseasons table
              SELECT *
              FROM z_i_productseasons
              WHERE product = @lv_material AND
                    productseason  = @ls_data-old_season AND
                    productseasonyear  = @ls_data-old_year AND
                    productcollection = @ls_data-old_collection
              INTO TABLE @lt_productseasons_old.

              IF sy-subrc = 0.
                lv_isvalid = abap_false.
                MESSAGE e068(zatg_mdm) INTO lv_message_text.
                APPEND lv_message_text TO lt_errors.
              ENDIF.

            ENDIF.

          ENDIF.


          READ TABLE lt_sgt_mapping INTO DATA(ls_sgt_mapping) WITH KEY dept_key = keys[ 1 ]-%param-department sgt_value = ls_data-old_reqsegment.
          IF sy-subrc <> 0.
            IF ( keys[ 1 ]-%param-department = 'BEAUTY' ).
              SELECT plant FROM i_plant WHERE plant = @ls_data-old_reqsegment INTO @DATA(lv_plant) . ENDSELECT.
              IF sy-subrc <> 0.
                lv_isvalid = abap_false.
                lv_message_text = TEXT-008. "Old Requirement Segment cannot be blank
                APPEND lv_message_text TO lt_errors.
              ENDIF.
            ELSE.
              lv_isvalid = abap_false.
              lv_message_text = TEXT-006. "Old Requirement Segment cannot be blank
              APPEND lv_message_text TO lt_errors.
            ENDIF.
          ENDIF.

        ENDIF.


        "Start- validate new material season from excel

        lv_isvalid = abap_true.

        lv_material =  |{ ls_data-new_material ALPHA = IN }|.

        SELECT * FROM i_product WHERE product = @lv_material INTO TABLE @lt_material.
        IF sy-subrc <> 0 AND lines( lt_errors ) EQ 0.
          lv_isvalid = abap_false.
          MESSAGE e064(zatg_mdm) INTO lv_message_text.
          APPEND lv_message_text TO lt_errors.

        ENDIF.

        " Master data check for new season, year, collection and theme
        SELECT *
        FROM z_i_seasons
        WHERE fshseason  = @ls_data-new_season
        INTO TABLE @lt_seasons.

        IF  sy-subrc <> 0.
          lv_isvalid = abap_false.
          MESSAGE e065(zatg_mdm) INTO lv_message_text.
          APPEND lv_message_text TO lt_errors.
        ELSE.

          SELECT *
          FROM z_i_seasons
          WHERE fshseason  = @ls_data-new_season AND
                fshseasonyear  = @ls_data-new_year
          INTO TABLE @lt_seasons.

          IF sy-subrc <> 0.
            lv_isvalid = abap_false.
            MESSAGE e066(zatg_mdm) INTO lv_message_text.
            APPEND lv_message_text TO lt_errors.
          ENDIF.

        ENDIF.


        SELECT *
        FROM z_i_collections
        WHERE fshcollection = @ls_data-new_collection
        INTO TABLE @lt_collection.

        IF sy-subrc <> 0.
          lv_isvalid = abap_false.
          MESSAGE e074(zatg_mdm) INTO lv_message_text.
          APPEND lv_message_text TO lt_errors.
        ENDIF.

        IF lv_isvalid = abap_true.

          SELECT *
          FROM z_i_collections
          WHERE fshseason  = @ls_data-new_season AND
                fshseasonyear  = @ls_data-new_year AND
                fshcollection = @ls_data-new_collection
          INTO TABLE @lt_collection.

          IF sy-subrc <> 0.
            lv_isvalid = abap_false.
            MESSAGE e074(zatg_mdm) INTO lv_message_text.
            APPEND TEXT-003 TO lt_errors.
          ENDIF.

        ENDIF.

        IF lv_isvalid = abap_true.

          IF ls_data-new_theme IS NOT INITIAL.

            SELECT *
            FROM z_i_themes
            WHERE fshtheme = @ls_data-new_theme
            INTO TABLE @lt_themes.

            IF sy-subrc <> 0.
              lv_isvalid = abap_false.
              MESSAGE e067(zatg_mdm) INTO lv_message_text.
              APPEND lv_message_text TO lt_errors.
            ENDIF.

            IF lv_isvalid = abap_true.

              SELECT *
              FROM z_i_themes
              WHERE fshseason  = @ls_data-new_season AND
                    fshseasonyear  = @ls_data-new_year AND
                    fshcollection = @ls_data-new_collection AND
                    fshtheme = @ls_data-new_theme
              INTO TABLE @lt_themes.

              IF sy-subrc <> 0 .
                lv_isvalid = abap_false.
                APPEND TEXT-007 TO lt_errors. "New Season/Year/Collection/Theme combination doesnt exist in Master Data
              ENDIF.

            ENDIF.

            IF lv_isvalid = abap_true.

              " Check if new season, year, collection and theme exists for the material in productseasons table
              SELECT *
              FROM z_i_productseasons
              WHERE product = @lv_material AND
                    productseason  = @ls_data-new_season AND
                    productseasonyear  = @ls_data-new_year AND
                    productcollection = @ls_data-new_collection AND
                    producttheme = @ls_data-new_theme
              INTO TABLE @DATA(lt_productseasons_new).

              IF sy-subrc = 0.
                lv_isvalid = abap_false.
                MESSAGE e068(zatg_mdm) INTO lv_message_text.
                APPEND lv_message_text TO lt_errors.
              ENDIF.

            ENDIF.

          ELSE.
            " Check if new season, year, collection and theme exists for the material in productseasons table
            SELECT *
            FROM z_i_productseasons
            WHERE product = @lv_material AND
                  productseason  = @ls_data-new_season AND
                  productseasonyear  = @ls_data-new_year AND
                  productcollection = @ls_data-new_collection
            INTO TABLE @lt_productseasons_new.

            IF sy-subrc = 0.
              lv_isvalid = abap_false.
              MESSAGE e068(zatg_mdm) INTO lv_message_text.
              APPEND lv_message_text TO lt_errors.
            ENDIF.

          ENDIF.


*          IF ls_data-new_reqsegment NOT IN lr_dept.. ""MDA-W0001 - FSD amendment, add RequirementSegment
*            lv_isvalid = abap_false.
*            lv_message_text = TEXT-008. "New Requirement Segment cannot be blank
*            APPEND lv_message_text TO lt_errors.
*          ENDIF.

*          IF NOT ( keys[ 1 ]-%param-department = 'ATI' AND ls_data-new_reqsegment = 'ATI' )
*            AND NOT ( keys[ 1 ]-%param-department = 'OUN' AND ls_data-new_reqsegment = 'OUN' )
*            .
*
*            IF ( keys[ 1 ]-%param-department = 'BEAUTY' ).
*              SELECT plant FROM i_plant WHERE plant = @ls_data-new_reqsegment INTO @DATA(lv_plant1) . ENDSELECT.
*              IF sy-subrc <> 0.
*                lv_isvalid = abap_false.
*                lv_message_text = TEXT-008. "Old Requirement Segment cannot be blank
*                APPEND lv_message_text TO lt_errors.
*              ENDIF.
*            ELSE.
*              lv_isvalid = abap_false.
*              lv_message_text = TEXT-006. "Old Requirement Segment cannot be blank
*              APPEND lv_message_text TO lt_errors.
*            ENDIF.
*          ENDIF.

          READ TABLE lt_sgt_mapping INTO ls_sgt_mapping WITH KEY dept_key = keys[ 1 ]-%param-department sgt_value = ls_data-new_reqsegment.
          IF sy-subrc <> 0.
            READ TABLE lt_sgt_mapping INTO ls_sgt_mapping WITH KEY dept_key = 'DEPARTMENT3'.
            IF sy-subrc = 0.
              SELECT plant FROM i_plant WHERE plant = @ls_data-new_reqsegment INTO @DATA(lv_plant2) . ENDSELECT.
              IF sy-subrc <> 0.
                lv_isvalid = abap_false.
                lv_message_text = TEXT-008. "Old Requirement Segment cannot be blank
                APPEND lv_message_text TO lt_errors.
              ENDIF.
            ELSE.
              lv_isvalid = abap_false.
              lv_message_text = TEXT-008. "Old Requirement Segment cannot be blank
              APPEND lv_message_text TO lt_errors.
            ENDIF.
          ENDIF.




          " material season combination IS NOT EXISTING in materialseason table - create entry
          IF lt_errors IS INITIAL AND lv_isvalid = abap_true.
            lv_material =  |{ ls_data-new_material ALPHA = IN }|.

            SELECT SINGLE * FROM zca_parameter WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND action_code = 'UPDATE_STATUS' INTO @DATA(ls_upd_stat).

            IF sy-subrc <> 0.
              failed-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid ) ).
              reported-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = TEXT-001 ) ) ).
              RETURN.
            ENDIF.

            SELECT SINGLE * FROM zca_parameter WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND action_code = 'PROC_STATUS' INTO @DATA(ls_proc_stat).

            IF sy-subrc <> 0.
              failed-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid ) ).
              reported-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = TEXT-001 ) ) ).
              RETURN.
            ENDIF.

            " check if the material season combination already exists in staging table
            SELECT * FROM z_r_mda_material_season WHERE materialnumber = @lv_material AND
                                                      oldseason = @ls_data-old_season AND
                                                      oldseasonyear = @ls_data-old_year AND
                                                      oldcollection = @ls_data-old_collection AND
                                                      oldtheme = @ls_data-old_theme AND
                                                      newseason = @ls_data-new_season AND
                                                      newseasonyear = @ls_data-new_year AND
                                                      newcollection = @ls_data-new_collection AND
                                                      newtheme = @ls_data-new_theme AND
                                                      seasonupdatestatus <> @ls_upd_stat-property_val3
                                                      INTO TABLE @DATA(lt_matseason).
            IF sy-subrc = 0 .
              APPEND TEXT-009 TO lt_errors. "Similar New Entry is awaiting Approval
            ELSE.

              lt_create = VALUE #( BASE lt_create (   materialnumber = lv_material
                                                      oldreqsegment = ls_data-old_reqsegment
                                                      oldseason = ls_data-old_season
                                                      oldseasonyear = ls_data-old_year
                                                      oldcollection = ls_data-old_collection
                                                      oldtheme = ls_data-old_theme
                                                      newreqsegment = ls_data-new_reqsegment
                                                      newseason = ls_data-new_season
                                                      newseasonyear = ls_data-new_year
                                                      newcollection = ls_data-new_collection
                                                      newtheme = ls_data-new_theme
                                                      seasonupdatestatus = ls_upd_stat-property_val1
                                                      processingstatus = ls_proc_stat-property_val1
                                                      uploaddate = cl_abap_context_info=>get_system_date( )
                                                      uploadtime = cl_abap_context_info=>get_system_time( )
                                                   ) ).
            ENDIF.
          ENDIF.

        ENDIF.


        "End- validate new material season from excel

        IF lt_errors IS NOT INITIAL.

          " Convert errors table to comma-separated string
          DATA(lv_error_string) = |{ REDUCE string( INIT lv_err = ``
                                                   FOR lv_val IN lt_errors
                                                   NEXT lv_err = COND #( WHEN lv_err IS INITIAL
                                                                       THEN lv_val
                                                                       ELSE |{ lv_err }, { lv_val }| ) ) }|.

          ls_error_log = CORRESPONDING #( ls_data ).
          ls_error_log-row_id = lv_tabix + 1.
          ls_error_log-error_message = lv_error_string.

          APPEND ls_error_log TO lt_error_log.

          CLEAR: lt_errors.

        ENDIF.
        " Process the valid data
        CLEAR: lt_errors.
        CLEAR: ls_error_log.

      ENDLOOP.

    ENDLOOP.

    IF lt_error_log IS NOT INITIAL.

      ls_error_log = CORRESPONDING #(
                         lhc_materialseason=>gc_mda_w0001_col_headers
                        ).

      INSERT ls_error_log INTO lt_error_log INDEX 1.
      DATA(lo_document) = xco_cp_xlsx=>document->empty( )->write_access( ).

      DATA(lo_sheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).

      DATA(lo_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->get_pattern( ).

      lo_sheet->select( lo_pattern
        )->row_stream(
        )->operation->write_from( REF #( lt_error_log )
        )->execute( ).

      DATA(lv_excel) = lo_document->get_file_content( ).

      result = VALUE #( ( %cid = keys[ 1 ]-%cid
                          %param = VALUE #( fileid = keys[ 1 ]-%param-fileid
                                            filestream = lv_excel ) ) ).

    ENDIF.

    DATA lv_error_text TYPE REF TO if_abap_behv_message.
    DATA lt_bo_errors TYPE STANDARD TABLE OF REF TO if_abap_behv_message.

    IF lt_error_log IS INITIAL AND lt_create IS NOT INITIAL.
      DATA(lv_failed) = createentries( EXPORTING it_create = lt_create iv_department = CONV #( keys[ 1 ]-%param-department )
                                       IMPORTING et_error = lt_bo_errors ).
      IF lv_failed = abap_true.
        result = VALUE #( ( %cid = keys[ 1 ]-%cid ) ).

        LOOP AT lt_bo_errors INTO DATA(ls_bo_error).
          failed-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid ) ).
          reported-materialseason = VALUE #( ( %cid = keys[ 1 ]-%cid %msg = ls_bo_error ) ).

        ENDLOOP.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD createentries.
    DATA: lv_department TYPE c LENGTH 20.
    DATA: lv_upload_id TYPE c LENGTH 10.
    DATA: lv_prefix TYPE c LENGTH 1.
    DATA: lv_number TYPE i.
    DATA: lv_found TYPE abap_bool VALUE abap_false.
    DATA lt_bo_errors TYPE STANDARD TABLE OF REF TO if_abap_behv_message.
    DATA ls_bo_error TYPE REF TO if_abap_behv_message.

    SELECT * FROM zca_parameter WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND action_code = 'DEPARTMENT' INTO TABLE @DATA(lt_dept_mapping).

    IF sy-subrc <> 0.
      MESSAGE e101(zatg_mdm) WITH iv_department '' '' INTO DATA(lv_msg).
      rv_failed = abap_true.
      ls_bo_error = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg ).
      APPEND ls_bo_error TO lt_bo_errors.
      RETURN.
    ENDIF.


    LOOP AT lt_dept_mapping INTO DATA(ls_dept_mapping).
      " Check prop_name1
      IF ls_dept_mapping-prop_name1 = iv_department OR
         ls_dept_mapping-prop_name1 CS iv_department OR
         iv_department CS ls_dept_mapping-prop_name1.
        lv_department = ls_dept_mapping-property_val1.
        lv_prefix = ls_dept_mapping-property_desc1.
        lv_found = abap_true.
        EXIT.
      ENDIF.

      " Check prop_name2
      IF ls_dept_mapping-prop_name2 = iv_department OR
         ls_dept_mapping-prop_name2 CS iv_department OR
         iv_department CS ls_dept_mapping-prop_name2.
        lv_department = ls_dept_mapping-property_val2.
        lv_prefix = ls_dept_mapping-property_desc2.
        lv_found = abap_true.
        EXIT.
      ENDIF.

      " Check prop_name3
      IF ls_dept_mapping-prop_name3 = iv_department OR
         ls_dept_mapping-prop_name3 CS iv_department OR
         iv_department CS ls_dept_mapping-prop_name3.
        lv_department = ls_dept_mapping-property_val3.
        lv_prefix = ls_dept_mapping-property_desc3.
        lv_found = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.


    " Handle department not found
    IF lv_found = abap_false.
      ls_bo_error = new_message_with_text( text = TEXT-000 ) ." Department not found in configuration
      APPEND ls_bo_error TO lt_bo_errors.
      rv_failed = abap_true.
      RETURN.
    ENDIF.

    SELECT *
    FROM zmda_season_mat
    WHERE seas_dept = @lv_department
    ORDER BY upload_id DESCENDING INTO TABLE @DATA(lt_seasonmatnr).

    IF sy-subrc <> 0.

      lv_number = 1.
      lv_upload_id = lv_prefix && |{ lv_number WIDTH = 9 ALIGN = RIGHT PAD = '0' }|.

    ELSE.
      lv_upload_id = lt_seasonmatnr[ 1 ]-upload_id.
      DATA(lv_part1) = lt_seasonmatnr[ 1 ]-upload_id+0(1).
      DATA(lv_part2) = lt_seasonmatnr[ 1 ]-upload_id+1(9).

      lv_number = lv_part2.
      lv_number = lv_number + 1.
      lv_upload_id = lv_part1 && |{ lv_number WIDTH = 9 ALIGN = RIGHT PAD = '0' }|.
    ENDIF.


    MODIFY ENTITIES OF z_r_mda_material_season IN LOCAL MODE
    ENTITY materialseason
    CREATE
    AUTO FILL CID
    SET FIELDS
    WITH VALUE #( FOR ls_create IN it_create ( %data = CORRESPONDING #( ls_create EXCEPT uploadid materialnumber department   )
                                               uploadid = lv_upload_id
                                               materialnumber = ls_create-materialnumber
                                               department = lv_department ) )
    MAPPED FINAL(ls_mapped)
    REPORTED FINAL(ls_reported)
    FAILED FINAL(ls_failed).


    LOOP AT ls_reported-materialseason INTO DATA(ls_rep).
      APPEND ls_rep-%msg TO lt_bo_errors.
    ENDLOOP.
    IF ls_failed IS NOT INITIAL.
      rv_failed = abap_true.
    ENDIF.

    et_error = CORRESPONDING #( lt_bo_errors ).


  ENDMETHOD.

ENDCLASS.
