CLASS zcl_otc_apj_stock_sharing_calc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA: gv_param_date    TYPE n LENGTH 2,
          gv_threshold_val TYPE i,
          gv_goodsmvmt     TYPE c LENGTH 3.

ENDCLASS.



CLASS zcl_otc_apj_stock_sharing_calc IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    DATA: lv_start_date TYPE dats.

    "get the parameter value of number of weeks maintained in parameter table and pass that as parameter
*    SELECT FROM z_i_ca_parameter
*       FIELDS actioncode, propname1, propertyval1
*       WHERE ricefid    = @zcl_atg_otc_constants=>gc_otc_e0030_ricef
*       INTO TABLE @DATA(lt_param).
*
*    IF lt_param IS NOT INITIAL.
*      gv_param_date    = VALUE #( lt_param[ actioncode = zcl_atg_otc_constants=>gc_otc_e0030_action propname1  = zcl_atg_otc_constants=>gc_otc_e0030_property ]-propertyval1 OPTIONAL ).
*      gv_threshold_val = VALUE #( lt_param[ actioncode = zcl_atg_otc_constants=>gc_otc_e0030_act_thrshld propname1  = zcl_atg_otc_constants=>gc_otc_e0030_prp_thrshld ]-propertyval1 OPTIONAL ).
**      gv_goodsmvmt     = VALUE #( lt_param[ actioncode = zcl_atg_otc_constants=>gc_otc_e0030_act_goodsmvmt propname1  = zcl_atg_otc_constants=>gc_otc_e0030_prp_goodsmvmt ]-propertyval1 ).
*
*      DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).
*      " Subtract days
*
*      DATA(lv_days_back) = gv_param_date * 7.
*      "start date
*      lv_start_date =  lv_current_date - lv_days_back.

    et_parameter_def = VALUE #(
    ( selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_date
      kind = if_apj_dt_exec_object=>parameter
      datatype = 'DATS' length = 8
      param_text = zcl_atg_otc_constants=>gc_otc_e0030_load_txt-p_date
      changeable_ind = abap_true
      lowercase_ind = abap_true )

     ( selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_full
      kind = if_apj_dt_exec_object=>parameter
      datatype = 'C' length = 1
      param_text = zcl_atg_otc_constants=>gc_otc_e0030_load_txt-p_full
      checkbox_ind = abap_true
      changeable_ind = abap_true )

    ( selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_delta
      kind = if_apj_dt_exec_object=>parameter
      datatype = 'C' length = 1
      param_text = zcl_atg_otc_constants=>gc_otc_e0030_load_txt-p_delta
      checkbox_ind = abap_true
      changeable_ind = abap_true ) ).

    et_parameter_val = VALUE #(
                           ( selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_date
                             kind = if_apj_dt_exec_object=>parameter
                             sign = 'I' option = 'BT'
                             low = cl_abap_context_info=>get_system_date( ) )

                           ( selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_full
                             kind = if_apj_dt_exec_object=>parameter
                             sign = 'I'
                             option = 'EQ'
                             low = '' )

                           ( selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_delta
                              kind = if_apj_dt_exec_object=>parameter
                              sign = 'I'
                              option = 'EQ'
                              low = '' ) ).

*    ENDIF.
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    TYPES: BEGIN OF ty_result,
             website            TYPE string,
             material           TYPE string,
             physicallocation   TYPE string,
             digitaltradingloc  TYPE c LENGTH 4,
             weekssaleparam     TYPE i,
             weekssaleqty       TYPE p LENGTH 15 DECIMALS 2,
             totalsaleqty       TYPE p LENGTH 15 DECIMALS 2,
             stocksharingpct    TYPE p LENGTH 5 DECIMALS 2,
             websiteregionalpct TYPE p LENGTH 5 DECIMALS 2,
             blmounassmono      TYPE c LENGTH 1,
             blmounass          TYPE c LENGTH 1,
             kwt                TYPE c LENGTH 1,
             sar                TYPE c LENGTH 1,
             uae                TYPE c LENGTH 1,
           END OF ty_result,

           tt_result TYPE STANDARD TABLE OF ty_result,

           " Define helper structure for website percentages
           BEGIN OF ty_website_pct,
             website    TYPE string,
             percentage TYPE p LENGTH 5 DECIMALS 2,
           END OF ty_website_pct,
           tt_website_pct TYPE STANDARD TABLE OF ty_website_pct.

    DATA: lt_final_data          TYPE STANDARD TABLE OF zotc_digi_ss_cal,
          lt_result              TYPE SORTED TABLE OF ty_result WITH NON-UNIQUE KEY material website,
          lt_ss_fix              TYPE SORTED TABLE OF z_r_otc_digi_ss_fix WITH UNIQUE KEY digiplatform region,
          lt_config_unsorted     TYPE STANDARD TABLE OF z_r_otc_digi_ss_fix,
          lt_website_percentages TYPE tt_website_pct,
          ls_delta_timestamp     TYPE zr_ca_sync_info.

    DATA: lv_brand         TYPE c LENGTH 20,
          lv_region        TYPE c LENGTH 3,
          lv_total_deficit TYPE p LENGTH 5 DECIMALS 2,
          lv_start_date    TYPE dats.
    TRY.
        DATA(l_log) = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_OTC_E0030'
                                                                                      subobject = 'ZSUBOBJ_E0030'
                                                                                      external_id = 'External ID' ) ).

        DATA(lv_free_text) = cl_bali_free_text_setter=>create( severity =
                                                              if_bali_constants=>c_severity_information
                                                              text = 'Job Started' ).

        l_log->add_item( item = lv_free_text ).

        cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(l_exception).
*    out->write( l_exception->get_text( ) ).
    ENDTRY.

    "get the parameter value of number of weeks maintained in parameter table and pass that as parameter
    SELECT FROM z_i_ca_parameter
       FIELDS actioncode, propname1, propertyval1
       WHERE ricefid    = @zcl_atg_otc_constants=>gc_otc_e0030_ricef
       INTO TABLE @DATA(lt_param).

    IF lt_param IS NOT INITIAL.
      gv_param_date    = VALUE #( lt_param[ actioncode = zcl_atg_otc_constants=>gc_otc_e0030_action propname1  = zcl_atg_otc_constants=>gc_otc_e0030_property ]-propertyval1 OPTIONAL ).

      DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).
      " Subtract days

      DATA(lv_days_back) = gv_param_date * 7.
      "start date
      lv_start_date =  lv_current_date - lv_days_back.

    ENDIF.
    " check if the job running is full load or delta load
    DATA(lv_full_load)  = it_parameters[ selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_full ]-low.
    DATA(lv_delta_load) = it_parameters[ selname = zcl_atg_otc_constants=>gc_otc_e0030_load-p_delta ]-low.
    TRY.
        l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_OTC_E0030'
                                                                                subobject = 'ZSUBOBJ_E0030'
                                                                                external_id = 'External ID' ) ).

        lv_free_text = cl_bali_free_text_setter=>create( severity =
                                                              if_bali_constants=>c_severity_information
                                                              text = |Load Type Selected - Full Load({ lv_full_load }) Delta Load ({ lv_delta_load  })| ).

        l_log->add_item( item = lv_free_text ).

        cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK.

      CATCH cx_bali_runtime INTO l_exception.
*    out->write( l_exception->get_text( ) ).
    ENDTRY.
    " if delta load is not initial then get the delta timestamp
    IF lv_delta_load IS NOT INITIAL.

      SELECT SINGLE * FROM zr_ca_sync_info
      WHERE wricef = 'OTC-E0030'
       AND  object = 'DELTA_TIMESTAMP'
       AND  eventtype = 'APPL_JOB'
       INTO @DATA(ls_sync_info).
      IF ls_sync_info IS NOT INITIAL.
        DATA(lv_timestamp) = |{ ls_sync_info-lastsyncdate }{ ls_sync_info-lastsynctime }.000000|.
        "Once the last run data is fetched, modify the record with latest time and date
        MODIFY ENTITY zr_ca_sync_info
        UPDATE FROM VALUE #( (  %key-wricef = 'OTC-E0030'
                                %key-object = 'DELTA_TIMESTAMP'
                                %key-eventtype = 'APPL_JOB'
                                lastsyncdate = cl_abap_context_info=>get_system_date( )
                                lastsynctime = cl_abap_context_info=>get_system_time( )
                                %control-lastsyncdate = if_abap_behv=>mk-on
                                %control-lastsynctime = if_abap_behv=>mk-on  ) ).
        COMMIT ENTITIES.
      ELSE.
        lv_timestamp = |{ cl_abap_context_info=>get_system_date(  ) }{ cl_abap_context_info=>get_system_time(  ) }.000000 |.
        MODIFY ENTITY zr_ca_sync_info
        CREATE FROM VALUE #( (  %cid  = '1'
                                wricef = 'OTC-E0030'
                                object = 'DELTA_TIMESTAMP'
                                eventtype = 'APPL_JOB'
                                lastsyncdate = cl_abap_context_info=>get_system_date( )
                                lastsynctime = cl_abap_context_info=>get_system_time( )
                                %control-wricef = if_abap_behv=>mk-on
                                %control-object = if_abap_behv=>mk-on
                                %control-eventtype = if_abap_behv=>mk-on
                                %control-lastsyncdate = if_abap_behv=>mk-on
                                %control-lastsynctime = if_abap_behv=>mk-on  ) ).
        COMMIT ENTITIES.
      ENDIF.
    ELSEIF lv_full_load IS NOT INITIAL.
      SELECT SINGLE 'X' AS abap_true
      FROM zr_ca_sync_info
      WHERE wricef = 'OTC-E0030'
      INTO @DATA(lv_exists).
      IF lv_exists IS NOT INITIAL.
        MODIFY ENTITY zr_ca_sync_info
        UPDATE FROM VALUE #( (  %key-wricef = 'OTC-E0030'
                                %key-object = 'DELTA_TIMESTAMP'
                                %key-eventtype = 'APPL_JOB'
                                lastsyncdate = cl_abap_context_info=>get_system_date( )
                                lastsynctime = cl_abap_context_info=>get_system_time( )
                                %control-lastsyncdate = if_abap_behv=>mk-on
                                %control-lastsynctime = if_abap_behv=>mk-on  ) ).
        COMMIT ENTITIES.
      ELSE.
        MODIFY ENTITY zr_ca_sync_info
      CREATE FROM VALUE #( (  %cid  = '1'
                              wricef = 'OTC-E0030'
                              object = 'DELTA_TIMESTAMP'
                              eventtype = 'APPL_JOB'
                              lastsyncdate = cl_abap_context_info=>get_system_date( )
                              lastsynctime = cl_abap_context_info=>get_system_time( )
                              %control-wricef = if_abap_behv=>mk-on
                              %control-object = if_abap_behv=>mk-on
                              %control-eventtype = if_abap_behv=>mk-on
                              %control-lastsyncdate = if_abap_behv=>mk-on
                              %control-lastsynctime = if_abap_behv=>mk-on  ) ).
        COMMIT ENTITIES.
      ENDIF.
      DELETE FROM zotc_digi_ss_cal.
    ENDIF.

    "get the article website mapping details
    SELECT FROM z_c_otc_digi_psites
    FIELDS website, digitaltradingloc
    INTO TABLE @DATA(lt_website_data).

    IF sy-subrc EQ 0.
      "get the quantity based on material and website
      SELECT FROM z_c_otc_digi_quantity_calc AS a INNER JOIN @lt_website_data AS b
      ON a~digiloc = b~digitaltradingloc
          FIELDS
              a~physicalstockloc,
              a~material,
              b~website,
              blmounassmono,
              blmounass,
              kwt,
              sar,
              uae,
              a~digiloc,
          SUM( quantity ) AS gross_week_sales_quantity,
          SUM( SUM( quantity ) ) OVER( PARTITION BY material ) AS total_material_sales
          WHERE creationdate > @lv_start_date
            AND quantity > 0
            AND ( @lv_full_load = @abap_true OR
                ( @lv_delta_load = @abap_true AND a~lastchangeddate >= @lv_timestamp ) )
          GROUP BY
              digiloc,
              physicalstockloc,
              material,
              b~website,
              blmounassmono,
              blmounass,
              kwt,
              sar,
              uae
          ORDER BY
              physicalstockloc,
              material,
              b~website
        INTO TABLE @DATA(lt_data).


      IF lt_data IS NOT INITIAL.
        lt_result = VALUE #( FOR ls_data IN lt_data
                               (  website          = ls_data-website
                                  material         = ls_data-material
                                  digitaltradingloc = ls_data-digiloc
                                  physicallocation = ls_data-physicalstockloc
                                  weekssaleparam   = VALUE #( lt_param[ propname1 = 'NUM_OF_WEEKS_SALES' actioncode = 'WEEKS' ]-propertyval1 )
                                  weekssaleqty     = ls_data-gross_week_sales_quantity
                                  totalsaleqty     = ls_data-total_material_sales
                                  stocksharingpct  = COND #( WHEN ls_data-total_material_sales > 0
                                                             THEN ( ls_data-gross_week_sales_quantity / ls_data-total_material_sales ) * 100
                                                             ELSE 0 )
                                  websiteregionalpct = 0  " Will be calculated below
                                  blmounassmono      = ls_data-blmounassmono
                                  blmounass          = ls_data-blmounass
                                  uae                = ls_data-uae
                                  kwt                = ls_data-kwt
                                  sar                = ls_data-sar
                                  ) ).

        " Get the fixed split data
        SELECT FROM z_c_otc_digi_ss_fix
          FIELDS region, digiplatform, ounass, blm, mono, splitcount
          INTO TABLE @lt_ss_fix.

        IF lt_result IS NOT INITIAL.
          " Group data by material for processing
          DATA(lt_material_groups) = VALUE string_table( FOR GROUPS <lf_group> OF <lf_line> IN lt_result
                                                GROUP BY <lf_line>-material
                                                ( <lf_group> ) ).

          LOOP AT lt_material_groups INTO DATA(lv_material).
            " Get all records for this material
            DATA(lt_material_data) = FILTER #( lt_result WHERE material = lv_material ).

            " Get the brand and region for this material
            lv_brand = COND #(
                  WHEN lt_data[ material = lv_material ]-blmounassmono = 'Y' THEN 'BLM_OUNASS_MONO'
                  WHEN lt_data[ material = lv_material ]-blmounass = 'Y' THEN 'BLM_OUNASS'
                  ELSE '' ).

            lv_region = COND #(
              WHEN lt_data[ material = lv_material ]-kwt = 'Y' THEN 'KWT'
              WHEN lt_data[ material = lv_material ]-sar = 'Y' THEN 'SAR'
              WHEN lt_data[ material = lv_material ]-uae = 'Y' THEN 'UAE'
              ELSE '' ).

            " Get website split configuration for this brand/region
            READ TABLE lt_ss_fix INTO DATA(ls_ss_config)
              WITH KEY region = lv_region digiplatform = lv_brand.

            IF sy-subrc = 0.
              " Convert the fixed percentages to a workable format
              lt_website_percentages = VALUE #(
                ( website = |OUNASS-{ ls_ss_config-region }| percentage = ls_ss_config-ounass )
                ( website = |BLM-{ ls_ss_config-region }|    percentage = ls_ss_config-blm )
                ( website = |MONO-{ ls_ss_config-region }|   percentage = ls_ss_config-mono )
              ).
              " Remove zero percentages (websites not active for this brand/region)
              DELETE lt_website_percentages WHERE percentage = 0.

              " Get website split configuration for this brand/region
              DATA(lt_split_config) = FILTER #( lt_ss_fix WHERE digiplatform = lv_brand AND region = lv_region ).

              " Check if website split count matches number of websites for this material
              DATA(lv_website_count) = lines( lt_material_data ).
              DATA(lv_split_count) = VALUE i( ).

              IF lines( lt_split_config ) > 0.
                lv_split_count = lt_split_config[ 1 ]-splitcount.
              ENDIF.

              IF lv_split_count = lv_website_count.
                " Get threshold percentage for this material
                DATA(lv_threshold_pct) = VALUE #( lt_param[ propname1 = 'THRESHOLD_SALES_VAL' actioncode = 'SALES_PCT' ]-propertyval1 ). " Replace with actual threshold logic

                " Check if any website has 0 sales
                DATA(lv_has_zero_sales) = xsdbool( line_exists( lt_material_data[ stocksharingpct = 0 ] ) ).

                IF lv_has_zero_sales = abap_true.
                  " Case 3: Use fixed percentages from Z_C_OTC_DIGI_SS_FIX
                  LOOP AT lt_material_data ASSIGNING FIELD-SYMBOL(<ls_material>).
                    READ TABLE lt_website_percentages INTO DATA(ls_web_pct)
                     WITH KEY website = <ls_material>-website.
                    IF sy-subrc = 0.
                      <ls_material>-websiteregionalpct = ls_web_pct-percentage.
                    ENDIF.
                    " Update the main table
                    MODIFY TABLE lt_result FROM <ls_material>.
                  ENDLOOP.

                ELSE.
                  " Check if all websites meet threshold
                  DATA(lv_all_meet_threshold) = abap_true.
                  LOOP AT lt_material_data INTO DATA(ls_check).
                    IF ls_check-stocksharingpct < lv_threshold_pct.
                      lv_all_meet_threshold = abap_false.
                      EXIT.
                    ENDIF.
                  ENDLOOP.

                  IF lv_all_meet_threshold = abap_true.
                    " Case 1: Use sales percentage as website share percentage
                    LOOP AT lt_material_data ASSIGNING <ls_material>.
                      <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
                      " Update the main table
                      MODIFY TABLE lt_result FROM <ls_material>.
                    ENDLOOP.

                  ELSE.
                    " Case 2: Adjust percentages based on threshold
                    DATA(lt_temp_data) = lt_material_data.
                    lv_total_deficit = 0. " Reset deficit for each material

                    " Calculate total deficit for websites below threshold
                    LOOP AT lt_temp_data INTO DATA(ls_below_threshold) WHERE stocksharingpct < lv_threshold_pct.
                      lv_total_deficit = lv_total_deficit + ( lv_threshold_pct - ls_below_threshold-stocksharingpct ).
                    ENDLOOP.

                    " Sort website percentages to find the highest one
                    SORT lt_website_percentages BY percentage DESCENDING.
                    READ TABLE lt_website_percentages INTO ls_web_pct INDEX 1.

                    " Adjust percentages
                    " First pass: Set web sites below threshold to threshold value
                    LOOP AT lt_temp_data ASSIGNING <ls_material>.
                      IF <ls_material>-stocksharingpct < lv_threshold_pct.
                        <ls_material>-websiteregionalpct = lv_threshold_pct.
                      ELSE.
                        <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
                      ENDIF.
                    ENDLOOP.

                    " Second pass: Deduct deficit from highest percentage website
                    " Find the website with highest configured percentage that also has sales >= threshold
                    DATA(ls_highest_website) = VALUE ty_result( ).
                    DATA(lv_found_highest) = abap_false.

                    LOOP AT lt_website_percentages INTO ls_web_pct.
                      READ TABLE lt_temp_data INTO DATA(ls_website_data)
                        WITH KEY website = ls_web_pct-website.
                      IF sy-subrc = 0 AND ls_website_data-stocksharingpct >= lv_threshold_pct.
                        ls_highest_website = ls_website_data.
                        lv_found_highest = abap_true.
                        EXIT.
                      ENDIF.
                    ENDLOOP.

                    " Deduct deficit from the highest website
                    IF lv_found_highest = abap_true.
                      LOOP AT lt_temp_data ASSIGNING <ls_material>
                        WHERE website = ls_highest_website-website.
                        <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct - lv_total_deficit.
                        " Ensure it doesn't go below 0
                        IF <ls_material>-websiteregionalpct < 0.
                          <ls_material>-websiteregionalpct = 0.
                        ENDIF.
                        EXIT.
                      ENDLOOP.
                    ENDIF.
                    " Update main table with all modified records
                    LOOP AT lt_temp_data INTO DATA(ls_updated).
                      MODIFY TABLE lt_result FROM ls_updated.
                    ENDLOOP.
                  ENDIF. " lv_all_meet_threshold
                ENDIF. " lv_has_zero_sales

              ELSE.
                " Split count doesn't match - add missing websites and use website percentages
                DATA(lt_existing_websites) = VALUE string_table( FOR ls_mat IN lt_material_data ( ls_mat-website ) ).

                " Find missing websites
                LOOP AT lt_website_percentages INTO ls_web_pct.
                  READ TABLE lt_existing_websites TRANSPORTING NO FIELDS WITH KEY table_line = ls_web_pct-website.
                  IF sy-subrc <> 0.
                    " Website is missing, add it
                    " Get sample data for material attributes
                    READ TABLE lt_material_data INTO DATA(ls_sample) INDEX 1.
                    IF sy-subrc = 0.
                      DATA(ls_new_website) = VALUE ty_result(
                        website          = ls_web_pct-website
                        material         = ls_sample-material
                        physicallocation = ls_sample-physicallocation
                        digitaltradingloc = ls_sample-digitaltradingloc
                        weekssaleparam   = ls_sample-weekssaleparam
                        weekssaleqty     = 0
                        totalsaleqty     = ls_sample-totalsaleqty
                        stocksharingpct  = 0
                        websiteregionalpct = ls_web_pct-percentage
                        blmounassmono    = ls_sample-blmounassmono
                        blmounass        = ls_sample-blmounass
                        kwt              = ls_sample-kwt
                        sar              = ls_sample-sar
                        uae              = ls_sample-uae
                      ).
                      " Add to both material data and main result
*                      APPEND ls_new_website TO lt_material_data.
                      INSERT ls_new_website INTO TABLE lt_result.
                    ENDIF.
                  ENDIF.
                ENDLOOP.

                " Now update the material data view after additions
                lt_material_data = FILTER #( lt_result WHERE material = lv_material ).

                " Now set website percentages for existing websites
                LOOP AT lt_material_data ASSIGNING <ls_material> WHERE weekssaleqty > 0.
                  READ TABLE lt_website_percentages INTO ls_web_pct
                    WITH KEY website = <ls_material>-website.
                  IF sy-subrc = 0.
                    <ls_material>-websiteregionalpct = ls_web_pct-percentage.
                  ELSE.
                    <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
                  ENDIF.
                  " Update the main table
                  MODIFY TABLE lt_result FROM <ls_material>.
                ENDLOOP.
              ENDIF. " lv_split_count = lv_website_count
            ELSE.
              " No configuration found, use sales percentage
              LOOP AT lt_material_data ASSIGNING <ls_material>.
                <ls_material>-websiteregionalpct = <ls_material>-stocksharingpct.
                " Update the main table
                MODIFY TABLE lt_result FROM <ls_material>.
              ENDLOOP.
            ENDIF. " sy-subrc = 0 for lt_ss_fix

          ENDLOOP. " lt_material_groups
        ENDIF. " lt_result IS NOT INITIAL
      ELSE.
        TRY.
            l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_OTC_E0030'
                                                                                    subobject = 'ZSUBOBJ_E0030'
                                                                                    external_id = 'External ID' ) ).

            lv_free_text = cl_bali_free_text_setter=>create( severity =
                                                             if_bali_constants=>c_severity_information
                                                             text = |No Data found from starting date - { lv_start_date } Onwards|  ).

            l_log->add_item( item = lv_free_text ).

            cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
            COMMIT WORK.

          CATCH cx_bali_runtime INTO l_exception.
*    out->write( l_exception->get_text( ) ).
        ENDTRY.
      ENDIF. " lt_data IS NOT INITIAL
    ENDIF. " sy-subrc EQ 0 for lt_website_data
    IF lt_result IS NOT INITIAL.
      lt_final_data = CORRESPONDING #( lt_result
                                       MAPPING physical_location = physicallocation
                                               digital_location  = digitaltradingloc
                                               weeks_sale_param  = weekssaleparam
                                               weeks_sale_qty    = weekssaleqty
                                               total_sale_qty    = totalsaleqty
                                               website_regional_pct = websiteregionalpct
                                               stock_sharing_pct = stocksharingpct
                                                ).
      MODIFY zotc_digi_ss_cal FROM TABLE @lt_final_data.
      IF sy-subrc = 0.
        TRY.
            l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_OTC_E0030'
                                                                                    subobject = 'ZSUBOBJ_E0030'
                                                                                    external_id = 'External ID' ) ).

            lv_free_text = cl_bali_free_text_setter=>create( severity = if_bali_constants=>c_severity_information
                                                             text = |Stock sharing data updated successfully| ).

            l_log->add_item( item = lv_free_text ).

            cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
            COMMIT WORK.

          CATCH cx_bali_runtime INTO l_exception.
*    out->write( l_exception->get_text( ) ).
        ENDTRY.
      ENDIF.
    ELSE.
      TRY.
          l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_OTC_E0030'
                                                                                  subobject = 'ZSUBOBJ_E0030'
                                                                                  external_id = 'External ID' ) ).

          lv_free_text = cl_bali_free_text_setter=>create( severity =
                                                           if_bali_constants=>c_severity_information
                                                           text = |No Data found for processing| ).

          l_log->add_item( item = lv_free_text ).

          cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
          COMMIT WORK.

        CATCH cx_bali_runtime INTO l_exception.
*    out->write( l_exception->get_text( ) ).
      ENDTRY.

    ENDIF.
    TRY.
        l_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = 'ZAPJ_LOG_OTC_E0030'
                                                                                subobject = 'ZSUBOBJ_E0030'
                                                                                external_id = 'External ID' ) ).

        lv_free_text = cl_bali_free_text_setter=>create( severity =
                                                         if_bali_constants=>c_severity_information
                                                         text = |Job Finished | ).

        l_log->add_item( item = lv_free_text ).

        cl_bali_log_db=>get_instance( )->save_log( log = l_log assign_to_current_appl_job = abap_true ).
        COMMIT WORK.

      CATCH cx_bali_runtime INTO l_exception.
*    out->write( l_exception->get_text( ) ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
