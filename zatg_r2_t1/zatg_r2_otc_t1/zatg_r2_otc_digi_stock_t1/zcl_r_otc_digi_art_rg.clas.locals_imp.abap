CLASS lsc_z_r_otc_digi_art_rg DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_digi_art_rg IMPLEMENTATION.

  METHOD save_modified.
*    TYPES: BEGIN OF ty_result,
*             website            TYPE string,
*             material           TYPE string,
*             physicallocation   TYPE string,
*             weekssaleparam     TYPE i,
*             weekssaleqty       TYPE p LENGTH 15 DECIMALS 2,
*             totalsaleqty       TYPE p LENGTH 15 DECIMALS 2,
*             stocksharingpct    TYPE p LENGTH 5 DECIMALS 2,
*             websiteregionalpct TYPE p LENGTH 5 DECIMALS 2,
*             blmounassmono      TYPE c LENGTH 1,
*             blmounass          TYPE c LENGTH 1,
*             kwt                TYPE c LENGTH 1,
*             sar                TYPE c LENGTH 1,
*             uae                TYPE c LENGTH 1,
*           END OF ty_result,
*
*           tt_result TYPE STANDARD TABLE OF ty_result,
*
*           " Define helper structure for website percentages
*           BEGIN OF ty_website_pct,
*             website    TYPE string,
*             percentage TYPE p LENGTH 5 DECIMALS 2,
*           END OF ty_website_pct,
*           tt_website_pct TYPE STANDARD TABLE OF ty_website_pct.
*
*    CONSTANTS: lc_prpname_website  TYPE z_i_ca_parameter-propname1 VALUE 'WEBSITE',
*               lc_actioncd_website TYPE z_i_ca_parameter-actioncode VALUE 'DIGITAL_PLATFORM'.
*
**    DATA(lv_start_date) = '20250101'.
*    DATA: lt_final_data          TYPE STANDARD TABLE OF zotc_digi_ss_cal,
*          lt_result              TYPE SORTED TABLE OF ty_result WITH NON-UNIQUE KEY material website,
*          lt_ss_fix              TYPE SORTED TABLE OF z_r_otc_digi_ss_fix WITH UNIQUE KEY digiplatform region,
*          lt_config_unsorted     TYPE STANDARD TABLE OF z_r_otc_digi_ss_fix,
*          lt_website_percentages TYPE tt_website_pct.
*
*    DATA: lv_brand         TYPE c LENGTH 20,
*          lv_region        TYPE c LENGTH 3,
*          lv_total_deficit TYPE p LENGTH 5 DECIMALS 2.
*
*    DATA(lt_material) = create-materialmapping.
*    IF lt_material IS NOT INITIAL.
*      "get the parameter value of number of weeks maintained in parameter table and pass that as parameter
*      SELECT FROM z_i_ca_parameter
*         FIELDS actioncode, propname1, propertyval1
*         WHERE ricefid    = @zcl_atg_otc_constants=>gc_otc_e0030_ricef
*         INTO TABLE @DATA(lt_param).
*      IF lt_param IS NOT INITIAL.
*        SELECT FROM z_i_otc_websitevh FIELDS website INTO TABLE @DATA(lt_website_vh).
*      ENDIF.
*
*      "get the article website mapping details
*      SELECT FROM z_c_otc_digi_psites
*      FIELDS website, digitaltradingloc
*      INTO TABLE @DATA(lt_website_data).
*
*      IF sy-subrc EQ 0.
*        "get the quantity based on material and website
*        SELECT FROM z_c_otc_digi_quantity_calc AS a
*        INNER JOIN @lt_website_data AS b
*        ON a~digiloc = b~digitaltradingloc
*            FIELDS
*                a~physicalstockloc,
*                a~material,
*                b~website,
*                a~blmounassmono,
*                a~blmounass,
*                a~kwt,
*                a~sar,
*                a~uae,
*            SUM( a~quantity ) AS gross_week_sales_quantity,
*            SUM( SUM( a~quantity ) ) OVER( PARTITION BY material ) AS total_material_sales
**          FOR ALL ENTRIES IN @lt_material
*            WHERE
**          a~material = @lt_material-matnr
**          postingdate >= @lv_start_date
**          AND
*            a~quantity > 0
*            GROUP BY
*                a~physicalstockloc,
*                a~material,
*                b~website,
*                a~blmounassmono,
*                a~blmounass,
*                a~kwt,
*                a~sar,
*                a~uae
*            ORDER BY
*                a~physicalstockloc,
*                a~material,
*                b~website
*          INTO TABLE @DATA(lt_table_material).
*        IF sy-subrc IS INITIAL.
*          SELECT FROM @lt_material AS a INNER JOIN @lt_table_material AS b
*              ON a~matnr = b~material
*              FIELDS a~matnr AS material, b~website, b~physicalstockloc, b~gross_week_sales_quantity,
*                     b~total_material_sales, b~blmounassmono, b~blmounass, b~kwt, b~sar, b~uae
*                     INTO TABLE @DATA(lt_data).
*        ENDIF.
*        IF lt_data IS NOT INITIAL.
*          lt_result = VALUE #( FOR ls_data IN lt_data
*                                 (  website          = ls_data-website
*                                    material         = ls_data-material
*                                    physicallocation = ls_data-physicalstockloc
*                                    weekssaleparam   = VALUE #( lt_param[ propname1 = 'NUM_OF_WEEKS_SALES' actioncode = 'WEEKS' ]-propertyval1 )
*                                    weekssaleqty     = ls_data-gross_week_sales_quantity
*                                    totalsaleqty     = ls_data-total_material_sales
*                                    stocksharingpct  = COND #( WHEN ls_data-total_material_sales > 0
*                                                               THEN ( ls_data-gross_week_sales_quantity / ls_data-total_material_sales ) * 100
*                                                               ELSE 0 )
*                                    websiteregionalpct = 0  " Will be calculated below
*                                    blmounassmono      = ls_data-blmounassmono
*                                    blmounass          = ls_data-blmounass
*                                    uae                = ls_data-uae
*                                    kwt                = ls_data-kwt
*                                    sar                = ls_data-sar
*                                    ) ).
*
*          " Get the fixed split data
*          SELECT FROM z_c_otc_digi_ss_fix
*            FIELDS region, digiplatform, ounass, blm, mono, splitcount
*            INTO TABLE @lt_ss_fix.
*
*
*          IF lt_result IS NOT INITIAL.
*            " Group data by material for processing
*            DATA(lt_material_groups) = VALUE string_table( FOR GROUPS <lf_group> OF <lf_line> IN lt_result
*                                                  GROUP BY <lf_line>-material
*                                                  ( <lf_group> ) ).
*
*            LOOP AT lt_material_groups INTO DATA(lv_material).
*              " Get all records for this material
*              DATA(lt_material_data) = FILTER #( lt_result WHERE material = lv_material ).
*
*              " Get the brand and region for this material
*              lv_brand = COND #(
*                    WHEN lt_data[ material = lv_material ]-blmounassmono = 'Y' THEN 'BLM_OUNASS_MONO'
*                    WHEN lt_data[ material = lv_material ]-blmounass = 'Y' THEN 'BLM_OUNASS'
*                    ELSE '' ).
*
*              lv_region = COND #(
*                WHEN lt_data[ material = lv_material ]-kwt = 'Y' THEN 'KWT'
*                WHEN lt_data[ material = lv_material ]-sar = 'Y' THEN 'SAR'
*                WHEN lt_data[ material = lv_material ]-uae = 'Y' THEN 'UAE'
*                ELSE '' ).
*
*              " Get website split configuration for this brand/region
*              READ TABLE lt_ss_fix INTO DATA(ls_ss_config)
*                WITH KEY region = lv_region digiplatform = lv_brand.
*
*              IF sy-subrc = 0.
*                " Convert the fixed percentages to a workable format
*                lt_website_percentages = VALUE #(
*                  ( website = 'Ounass' percentage = ls_ss_config-ounass )
*                  ( website = 'BLM'    percentage = ls_ss_config-blm )
*                  ( website = 'Mono'   percentage = ls_ss_config-mono )
*                ).
*                " Remove zero percentages (websites not active for this brand/region)
*                DELETE lt_website_percentages WHERE percentage = 0.
*
*                " Get website split configuration for this brand/region
*                DATA(lt_split_config) = FILTER #( lt_ss_fix WHERE digiplatform = lv_brand AND region = lv_region ).
*
*                " Check if website split count matches number of websites for this material
*                DATA(lv_website_count) = lines( lt_material_data ).
*                DATA(lv_split_count) = VALUE i( ).
*
*                IF lines( lt_split_config ) > 0.
*                  lv_split_count = lt_split_config[ 1 ]-splitcount.
*                ENDIF.
*
*                IF lv_split_count = lv_website_count.
*                  " Get threshold percentage for this material
*                  DATA(lv_threshold_pct) = VALUE #( lt_param[ propname1 = 'THRESHOLD_SALES_VAL' actioncode = 'SALES_PCT' ]-propertyval1 ). " Replace with actual threshold logic
*
*                  " Check if any website has 0 sales
*                  DATA(lv_has_zero_sales) = xsdbool( line_exists( lt_material_data[ stocksharingpct = 0 ] ) ).
*
*                  IF lv_has_zero_sales = abap_true.
*                    " Case 3: Use fixed percentages from Z_C_OTC_DIGI_SS_FIX
*                    LOOP AT lt_material_data ASSIGNING FIELD-SYMBOL(<ls_material>).
*                      READ TABLE lt_website_percentages INTO DATA(ls_web_pct)
*                       WITH KEY website = <ls_material>-website.
*                      IF sy-subrc = 0.
*                        <ls_material>-websiteregionalpct = ls_web_pct-percentage.
*                      ENDIF.
*                      " Update the main table
*                      MODIFY TABLE lt_result FROM <ls_material>.
*                    ENDLOOP.
*
*                  ELSE.
*                    " Check if all websites meet threshold
*                    DATA(lv_all_meet_threshold) = abap_true.
*                    LOOP AT lt_material_data INTO DATA(ls_check).
*                      IF ls_check-stocksharingpct < lv_threshold_pct.
*                        lv_all_meet_threshold = abap_false.
*                        EXIT.
*                      ENDIF.
*                    ENDLOOP.
*
*                    IF lv_all_meet_threshold = abap_true.
*                      " Case 1: Use sales percentage as website share percentage
*                      LOOP AT lt_material_data ASSIGNING <ls_material>.
*                        <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
*                        " Update the main table
*                        MODIFY TABLE lt_result FROM <ls_material>.
*                      ENDLOOP.
*
*                    ELSE.
*                      " Case 2: Adjust percentages based on threshold
*                      DATA(lt_temp_data) = lt_material_data.
*                      lv_total_deficit = 0. " Reset deficit for each material
*
*                      " Calculate total deficit for websites below threshold
*                      LOOP AT lt_temp_data INTO DATA(ls_below_threshold) WHERE stocksharingpct < lv_threshold_pct.
*                        lv_total_deficit = lv_total_deficit + ( lv_threshold_pct - ls_below_threshold-stocksharingpct ).
*                      ENDLOOP.
*
*                      " Sort website percentages to find the highest one
*                      SORT lt_website_percentages BY percentage DESCENDING.
*                      READ TABLE lt_website_percentages INTO ls_web_pct INDEX 1.
*
*                      " Adjust percentages
*                      " First pass: Set websites below threshold to threshold value
*                      LOOP AT lt_temp_data ASSIGNING <ls_material>.
*                        IF <ls_material>-stocksharingpct < lv_threshold_pct.
*                          <ls_material>-websiteregionalpct = lv_threshold_pct.
*                        ELSE.
*                          <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
*                        ENDIF.
*                      ENDLOOP.
*
*                      " Second pass: Deduct deficit from highest percentage website
*                      " Find the website with highest configured percentage that also has sales >= threshold
*                      DATA(ls_highest_website) = VALUE ty_result( ).
*                      DATA(lv_found_highest) = abap_false.
*
*                      LOOP AT lt_website_percentages INTO ls_web_pct.
*                        READ TABLE lt_temp_data INTO DATA(ls_website_data)
*                          WITH KEY website = ls_web_pct-website.
*                        IF sy-subrc = 0 AND ls_website_data-stocksharingpct >= lv_threshold_pct.
*                          ls_highest_website = ls_website_data.
*                          lv_found_highest = abap_true.
*                          EXIT.
*                        ENDIF.
*                      ENDLOOP.
*
*                      " Deduct deficit from the highest website
*                      IF lv_found_highest = abap_true.
*                        LOOP AT lt_temp_data ASSIGNING <ls_material>
*                          WHERE website = ls_highest_website-website.
*                          <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct - lv_total_deficit.
*                          " Ensure it doesn't go below 0
*                          IF <ls_material>-websiteregionalpct < 0.
*                            <ls_material>-websiteregionalpct = 0.
*                          ENDIF.
*                          EXIT.
*                        ENDLOOP.
*                      ENDIF.
*                      " Update main table with all modified records
*                      LOOP AT lt_temp_data INTO DATA(ls_updated).
*                        MODIFY TABLE lt_result FROM ls_updated.
*                      ENDLOOP.
*                    ENDIF. " lv_all_meet_threshold
*                  ENDIF. " lv_has_zero_sales
*
*                ELSE.
*                  " Split count doesn't match - add missing websites and use website percentages
*                  DATA(lt_existing_websites) = VALUE string_table( FOR ls_mat IN lt_material_data ( ls_mat-website ) ).
*
*                  " Find missing websites
*                  LOOP AT lt_website_percentages INTO ls_web_pct.
*                    READ TABLE lt_existing_websites TRANSPORTING NO FIELDS WITH KEY table_line = ls_web_pct-website.
*                    IF sy-subrc <> 0.
*                      " Website is missing, add it
*                      " Get sample data for material attributes
*                      READ TABLE lt_material_data INTO DATA(ls_sample) INDEX 1.
*                      IF sy-subrc = 0.
*                        DATA(ls_new_website) = VALUE ty_result(
*                          website          = ls_web_pct-website
*                          material         = ls_sample-material
*                          physicallocation = ls_sample-physicallocation
*                          weekssaleparam   = ls_sample-weekssaleparam
*                          weekssaleqty     = 0
*                          totalsaleqty     = ls_sample-totalsaleqty
*                          stocksharingpct  = 0
*                          blmounassmono    = ls_sample-blmounassmono
*                          blmounass        = ls_sample-blmounass
*                          kwt              = ls_sample-kwt
*                          sar              = ls_sample-sar
*                          uae              = ls_sample-uae
*                          websiteregionalpct = ls_web_pct-percentage
*                        ).
*                        " Add to both material data and main result
**                      APPEND ls_new_website TO lt_material_data.
*                        INSERT ls_new_website INTO TABLE lt_result.
*                      ENDIF.
*                    ENDIF.
*                  ENDLOOP.
*
*                  " Now update the material data view after additions
*                  lt_material_data = FILTER #( lt_result WHERE material = lv_material ).
*
*                  " Now set website percentages for existing websites
*                  LOOP AT lt_material_data ASSIGNING <ls_material> WHERE weekssaleqty > 0.
*                    READ TABLE lt_website_percentages INTO ls_web_pct
*                      WITH KEY website = <ls_material>-website.
*                    IF sy-subrc = 0.
*                      <ls_material>-websiteregionalpct = ls_web_pct-percentage.
*                    ELSE.
*                      <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
*                    ENDIF.
*                    " Update the main table
*                    MODIFY TABLE lt_result FROM <ls_material>.
*                  ENDLOOP.
*                ENDIF. " lv_split_count = lv_website_count
*              ELSE.
*                " No configuration found, use sales percentage
*                LOOP AT lt_material_data ASSIGNING <ls_material>.
*                  <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
*                  " Update the main table
*                  MODIFY TABLE lt_result FROM <ls_material>.
*                ENDLOOP.
*              ENDIF. " sy-subrc = 0 for lt_ss_fix
*
*            ENDLOOP. " lt_material_groups
*          ENDIF. " lt_result IS NOT INITIAL
*        ENDIF. " lt_data IS NOT INITIAL
*      ENDIF. " sy-subrc EQ 0 for lt_websi
*      IF lt_result IS NOT INITIAL.
*        lt_final_data = CORRESPONDING #( lt_result
*                                 MAPPING physical_location = physicallocation
*                                                 weeks_sale_param  = weekssaleparam
*                                                 weeks_sale_qty    = weekssaleqty
*                                                 total_sale_qty    = totalsaleqty
*                                                 website_regional_pct = websiteregionalpct
*                                                 stock_sharing_pct = stocksharingpct
*                                                  ).
*        MODIFY zotc_digi_ss_cal FROM TABLE @lt_final_data.
*      ENDIF.
*    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_materialmapping DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR materialmapping RESULT result.

    METHODS validatearticle FOR VALIDATE ON SAVE
      IMPORTING keys FOR materialmapping~validatearticle.

    METHODS loadexcelcontent FOR MODIFY
      IMPORTING keys FOR ACTION materialmapping~loadexcelcontent.

ENDCLASS.

CLASS lhc_materialmapping IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD validatearticle.
    READ ENTITIES OF z_r_otc_digi_art_rg IN LOCAL MODE
    ENTITY materialmapping
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result).

    IF sy-subrc EQ 0 AND lt_result IS NOT INITIAL.
      "digital sharing location validation

      DATA(lt_temp) = lt_result[].
      SORT lt_temp BY matnr.
      SELECT FROM i_productstdvh AS mara RIGHT OUTER JOIN @lt_temp AS data
      ON mara~product = data~matnr
      FIELDS mara~product AS article, data~matnr AS excelarticle
      INTO TABLE @DATA(lt_valid_article).
      IF lt_valid_article IS NOT INITIAL AND sy-subrc IS INITIAL.
        failed-materialmapping = VALUE #( BASE failed-materialmapping FOR ls_article IN lt_valid_article WHERE ( article IS INITIAL )
                                        (  %key-matnr = ls_article-excelarticle ) ).
        reported-materialmapping = VALUE #( BASE reported-materialmapping FOR ls_article IN lt_valid_article WHERE ( article IS INITIAL )
                                          ( %key-matnr = ls_article-excelarticle
                                             %msg = new_message(
                                             id       = 'ZATG_OTC'
                                             number   = '001'
                                             severity = if_abap_behv_message=>severity-error
                                             v1       = |/{ ls_article-excelarticle ALPHA = OUT }|
                                           ) ) ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD loadexcelcontent.
    DATA: lt_material       TYPE STANDARD TABLE OF z_r_otc_digi_art_rg,
          lt_create_records TYPE TABLE FOR CREATE z_r_otc_digi_art_rg,
          lt_update_records TYPE TABLE FOR UPDATE z_r_otc_digi_art_rg,
          lt_reported       TYPE RESPONSE FOR REPORTED z_r_otc_digi_art_rg,
          lt_failed         TYPE RESPONSE FOR FAILED z_r_otc_digi_art_rg,
          lt_mapped_info    TYPE RESPONSE FOR MAPPED  z_r_otc_digi_art_rg.

    " calling the class to extract the excel data uploaded
    zcl_ca_extract_excel_data=>readexceldata( EXPORTING iv_ricef_id   = keys[ 1 ]-%param-ricef_id
                                                        iv_file_id    = keys[ 1 ]-%param-file_id
                                                        iv_table_type = 'Z_R_OTC_DIGI_ART_RG'
                                              IMPORTING er_excel_data = DATA(lr_data)
                                                        es_excel_info = DATA(ls_excelinfo) ).

    FIELD-SYMBOLS <lf_t_temp_data> TYPE STANDARD TABLE.
    ASSIGN lr_data->* TO <lf_t_temp_data>.

    lt_material = CORRESPONDING #( <lf_t_temp_data> ).
    IF lt_material IS NOT INITIAL.

      DATA(lt_temp) = lt_material[].
      SORT lt_temp BY matnr.
      DELETE ADJACENT DUPLICATES FROM lt_temp COMPARING matnr.

      LOOP AT lt_material ASSIGNING FIELD-SYMBOL(<lf_prod_group>).
        <lf_prod_group>-matnr = |{ <lf_prod_group>-matnr ALPHA = IN WIDTH = 18 }|.
      ENDLOOP.

      DATA(lv_count_temp) = lines( lt_temp ).
      DATA(lv_count_data) = lines( lt_material ).

      IF lv_count_temp = lv_count_data.

      ELSEIF lv_count_temp < lv_count_data.
        DATA(lt_difference) = lt_material[].
        CLEAR lt_difference.

        lt_difference = VALUE #(
                  FOR ls_entry IN lt_material
              LET lv_valid = COND boolean_flg( WHEN NOT line_exists(
                                                            lt_temp[ matnr = ls_entry-matnr
                                                                    ] )
                                               THEN abap_true
                                               ELSE abap_false )
              IN  ( LINES OF COND #( WHEN lv_valid = abap_true THEN VALUE #( ( ls_entry ) ) ) ) ).
        IF lt_difference IS NOT INITIAL.

          failed-materialmapping = VALUE #( BASE failed-materialmapping FOR ls_diff IN lt_difference
                                       ( %key-matnr           = ls_diff-matnr ) ).
          reported-materialmapping = VALUE #( BASE reported-materialmapping FOR ls_diff IN lt_difference
                                         ( %key-matnr           = ls_diff-matnr
                                                              %msg     = new_message(
                                                              id       = 'ZATG_OTC'
                                                              number   = '001'
                                                              severity = if_abap_behv_message=>severity-error
                                                              v1       = |/{ ls_diff-matnr }|
                                                               ) ) ).
        ENDIF.
      ENDIF.
*  getting the new record that is passed from the excel
      SELECT * FROM @lt_material AS ls_excel_data
        WHERE NOT EXISTS (
          SELECT 1 FROM z_r_otc_digi_art_rg AS ls_saved
            WHERE ls_saved~matnr = ls_excel_data~matnr )
        INTO TABLE @DATA(lt_create).

      IF sy-subrc IS INITIAL AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_prod_group_create>).
          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( <lf_prod_group_create> CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        IF lt_create_records IS NOT INITIAL.

          MODIFY ENTITIES OF z_r_otc_digi_art_rg IN LOCAL MODE
                 ENTITY materialmapping
                 CREATE FROM lt_create_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.

      " Getting the existing record to overwrite the value
      SELECT *
        FROM @lt_material AS ls_excel_data
               INNER JOIN
                 z_r_otc_digi_art_rg AS ls_saved ON  ls_excel_data~matnr = ls_saved~matnr
        INTO TABLE @DATA(lt_update).

      IF sy-subrc IS INITIAL AND lt_update IS NOT INITIAL.
        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_prod_group_update>).
          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( <lf_prod_group_update>-ls_excel_data CHANGING CONTROL ).
        ENDLOOP.

        IF lt_update_records IS NOT INITIAL.
          MODIFY ENTITIES OF z_r_otc_digi_art_rg IN LOCAL MODE
                 ENTITY materialmapping
                 UPDATE FROM lt_update_records
                 MAPPED lt_mapped_info
                 FAILED lt_failed
                 REPORTED lt_reported.
        ENDIF.
      ENDIF.
    ENDIF.

    " deleting the entry from the staging table zca_file_upload
    DATA(lv_ricef_id) = keys[ 1 ]-%param-ricef_id.
    DATA(lv_file_id) = keys[ 1 ]-%param-file_id.

    DELETE FROM zca_file_upload WHERE ricef_id = @lv_ricef_id AND file_id = @lv_file_id. "#EC CI_SUBRC

  ENDMETHOD.

ENDCLASS.
