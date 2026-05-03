CLASS lhc_promomarkdownsummary DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR promomarkdownsummary RESULT result.

    METHODS get_brand_data FOR READ
      IMPORTING keys FOR FUNCTION promomarkdownsummary~get_brand_data RESULT result.

    METHODS get_consoli_data FOR READ
      IMPORTING keys FOR FUNCTION promomarkdownsummary~get_consoli_data RESULT result.

    METHODS get_depth_data FOR READ
      IMPORTING keys FOR FUNCTION promomarkdownsummary~get_depth_data RESULT result.

    METHODS get_season_data FOR READ
      IMPORTING keys FOR FUNCTION promomarkdownsummary~get_season_data RESULT result.

ENDCLASS.

CLASS lhc_promomarkdownsummary IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  "Consolidated Report

  METHOD get_consoli_data.

    DATA: lv_event_id TYPE zeventid.

    "======================================================================
    " 1) Event range from keys (you already had this)
    "======================================================================
    DATA lt_eventids TYPE RANGE OF zeventid.
    lt_eventids = VALUE #( FOR key IN keys ( sign = 'I' option = 'EQ' low = key-eventid ) ).

    "======================================================================
    " 2) Fetch distinct priceplans for those events
    "======================================================================
    SELECT DISTINCT priceplan, eventid
      FROM z_i_ret_markdownevntitm
      WHERE eventid IN @lt_eventids
        AND priceplan IS NOT INITIAL
      INTO TABLE @DATA(lt_price_plans).
    IF lt_price_plans IS INITIAL.
      RETURN.
    ENDIF.

    "======================================================================
    " 3) Collect all items across all priceplans (append, not overwrite)
    "======================================================================
    DATA lt_items_all TYPE TABLE OF zst_ppd_det_item_sty.
    LOOP AT lt_price_plans INTO DATA(ls_plan).
      DATA lt_items_one TYPE TABLE OF zst_ppd_det_item_sty.
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = ls_plan-priceplan
        TABLES
          et_items        = lt_items_one.
      IF lt_items_one IS NOT INITIAL.
        APPEND LINES OF lt_items_one TO lt_items_all.
      ENDIF.
    ENDLOOP.
    IF lt_items_all IS INITIAL.
      RETURN.
    ENDIF.

    "======================================================================
    " 4) Build RANGE tables using EXACT DDIC types for columns used in WHERE
    "======================================================================
    "Range for i_product-product
    DATA lr_product TYPE RANGE OF i_product-product.
    lr_product = VALUE #( FOR it IN lt_items_all
                          ( sign = 'I' option = 'EQ'
                            low = CONV i_product-product( it-material ) ) ).

    "Range for stockdata (matnr, valuation_area)
    DATA lr_matnr TYPE RANGE OF z_i_ret_priceplan_stockdata-matnr.
    DATA lr_valuation_area TYPE RANGE OF z_i_ret_priceplan_stockdata-valuation_area.
    lr_matnr = VALUE #( FOR it IN lt_items_all
                        ( sign = 'I' option = 'EQ'
                          low = CONV z_i_ret_priceplan_stockdata-matnr( it-material ) ) ).
    lr_valuation_area = VALUE #( FOR it IN lt_items_all
                                 ( sign = 'I' option = 'EQ'
                                   low = CONV z_i_ret_priceplan_stockdata-valuation_area( it-plant ) ) ).

    "Range for seasondata-material
    DATA lr_season_mat TYPE RANGE OF z_i_ret_priceplan_seasondata-material.
    lr_season_mat = VALUE #( FOR it IN lt_items_all
                             ( sign = 'I' option = 'EQ'
                               low = CONV z_i_ret_priceplan_seasondata-material( it-material ) ) ).

    "======================================================================
    " 5) Product master (category & generic) via range
    "======================================================================
    TYPES: BEGIN OF ty_prod,
             product                       TYPE i_product-product,
             productcategory               TYPE i_product-productcategory,
             crossplantconfigurableproduct TYPE i_product-crossplantconfigurableproduct,
           END OF ty_prod.
    DATA lt_product TYPE HASHED TABLE OF ty_prod WITH UNIQUE KEY product.
    SELECT product,
           productcategory,
           crossplantconfigurableproduct
      FROM i_product
      WHERE product IN @lr_product
      INTO TABLE @DATA(lt_product_std).
    lt_product = CORRESPONDING #( lt_product_std ).

    "======================================================================
    " 6) Base stock/price (material + plant) using ranges
    "======================================================================
    TYPES: BEGIN OF ty_price,
             matnr                   TYPE z_i_ret_priceplan_stockdata-matnr,
             valuation_area          TYPE z_i_ret_priceplan_stockdata-valuation_area,
             price_control_indicator TYPE z_i_ret_priceplan_stockdata-price_control_indicator,
             standard_price          TYPE z_i_ret_priceplan_stockdata-standard_price,
             moving_price            TYPE z_i_ret_priceplan_stockdata-moving_price,
             currency                TYPE z_i_ret_priceplan_stockdata-currency,
             salk3                   TYPE z_i_ret_priceplan_stockdata-salk3,
             lbkum                   TYPE z_i_ret_priceplan_stockdata-lbkum,
             baseunit                TYPE z_i_ret_priceplan_stockdata-baseunit,
           END OF ty_price.
    DATA lt_price_base TYPE HASHED TABLE OF ty_price WITH UNIQUE KEY matnr valuation_area.
    SELECT matnr,
           valuation_area,
           price_control_indicator,
           standard_price,
           moving_price,
           currency,
           salk3,
           lbkum,
           baseunit
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr IN @lr_matnr
        AND valuation_area IN @lr_valuation_area
      INTO TABLE @DATA(lt_price_base_std).
    lt_price_base = CORRESPONDING #( lt_price_base_std ).

    "======================================================================
    " 7) Aggregated variant stock/price (generic + plant)
    "   Use joins and ranges (no tuple-IN required)
    "======================================================================
    TYPES: BEGIN OF ty_price_var,
             crossplantconfigurableproduct TYPE i_product-crossplantconfigurableproduct,
             valuation_area                TYPE z_i_ret_priceplan_stockdata-valuation_area,
             salk3                         TYPE z_i_ret_priceplan_stockdata-salk3,
             lbkum                         TYPE z_i_ret_priceplan_stockdata-lbkum,
             moving_price                  TYPE z_i_ret_priceplan_stockdata-moving_price,
             standard_price                TYPE z_i_ret_priceplan_stockdata-standard_price,
             currency                      TYPE z_i_ret_priceplan_stockdata-currency,
             price_control_indicator       TYPE z_i_ret_priceplan_stockdata-price_control_indicator,
             baseunit                      TYPE z_i_ret_priceplan_stockdata-baseunit,
           END OF ty_price_var.
    DATA lt_price_var TYPE HASHED TABLE OF ty_price_var
         WITH UNIQUE KEY crossplantconfigurableproduct valuation_area.

    SELECT p~crossplantconfigurableproduct AS crossplantconfigurableproduct,
           s~valuation_area               AS valuation_area,
           SUM( s~salk3 )                 AS salk3,
           SUM( s~lbkum )                 AS lbkum,
           SUM( s~moving_price )          AS moving_price,
           SUM( s~standard_price )        AS standard_price,
           MAX( s~currency )              AS currency,
           MAX( s~price_control_indicator ) AS price_control_indicator,
           MAX( s~baseunit )              AS baseunit
      FROM z_i_ret_priceplan_stockdata AS s
      INNER JOIN i_product AS p ON p~product = s~matnr
      INNER JOIN z_a_ret_priceplan_plantdata AS v
              ON v~product = p~product
             AND v~plant   = s~valuation_area
      WHERE p~product IN @lr_product
        AND s~valuation_area IN @lr_valuation_area
        AND p~crossplantconfigurableproduct IS NOT INITIAL
      GROUP BY p~crossplantconfigurableproduct, s~valuation_area
      INTO TABLE @DATA(lt_price_var_std).
    lt_price_var = CORRESPONDING #( lt_price_var_std ).

    "======================================================================
    " 8) Season info using range
    "======================================================================
    TYPES: BEGIN OF ty_season,
             material          TYPE z_i_ret_priceplan_seasondata-material,
             season            TYPE z_i_ret_priceplan_seasondata-season,
             season_collection TYPE z_i_ret_priceplan_seasondata-season_collection,
           END OF ty_season.
    DATA lt_season TYPE HASHED TABLE OF ty_season WITH UNIQUE KEY material.
    SELECT material, season, season_collection
      FROM z_i_ret_priceplan_seasondata
      WHERE material IN @lr_season_mat
      INTO TABLE @DATA(lt_season_std).
    lt_season = CORRESPONDING #( lt_season_std ).

    "======================================================================
    " 9) Build item-level results (safe pricing & margins)
    "    + Track distinct (season, material) pairs for linesonoffer
    "======================================================================
    " NEW: capture distinct season-material pairs
    TYPES: BEGIN OF ty_season_mat,
             season   TYPE z_i_ret_priceplan_seasondata-season,
             material TYPE z_i_ret_priceplan_seasondata-material,
           END OF ty_season_mat.
    DATA lt_season_mat TYPE HASHED TABLE OF ty_season_mat
         WITH UNIQUE KEY season material.

    DATA lt_result_tmp TYPE STANDARD TABLE OF z_a_ret_priceplan_season WITH EMPTY KEY.
    DATA: lv_currency1 TYPE waers.

    LOOP AT lt_items_all ASSIGNING FIELD-SYMBOL(<fs_item>).

      "Product master (category & generic)
      DATA(ls_prod) = VALUE ty_prod( ).
      READ TABLE lt_product
        WITH KEY product = CONV i_product-product( <fs_item>-material )
        INTO ls_prod.

      "Season lookup
      DATA(ls_season) = VALUE ty_season( ).
      READ TABLE lt_season
        WITH KEY material = CONV z_i_ret_priceplan_seasondata-material( <fs_item>-material )
        INTO ls_season.

      "Derive price & cost
      DATA lv_currency TYPE z_i_ret_priceplan_stockdata-currency.
      DATA lv_price    TYPE decfloat34.
      DATA lv_cost     TYPE decfloat34.
      DATA: lv_full_unit   TYPE decfloat34,
            lv_promo_unit  TYPE decfloat34,
            lv_orig_retail TYPE decfloat34,
            lv_disc_retail TYPE decfloat34.
      CLEAR: lv_currency, lv_price, lv_cost.

      IF ls_prod-productcategory = '00'. "Variant-specific item
        DATA(ls_p) = VALUE ty_price( ).
        READ TABLE lt_price_base
          WITH KEY matnr          = CONV z_i_ret_priceplan_stockdata-matnr( <fs_item>-material )
                   valuation_area = CONV z_i_ret_priceplan_stockdata-valuation_area( <fs_item>-plant )
          INTO ls_p.
        IF sy-subrc = 0.
          lv_currency1 = ls_p-currency.
          lv_price = COND decfloat34(
                      WHEN ls_p-price_control_indicator = 'S' AND ls_p-standard_price IS NOT INITIAL THEN ls_p-standard_price
                      WHEN ls_p-price_control_indicator = 'V' AND ls_p-moving_price   IS NOT INITIAL THEN ls_p-moving_price
                      ELSE 0 ).
          lv_cost  = CONV decfloat34( <fs_item>-stock ) * lv_price.
        ENDIF.

      ELSEIF ls_prod-productcategory = '01'. "Generic (cross-plant configurable)
        DATA(ls_pg) = VALUE ty_price_var( ).
        READ TABLE lt_price_var
          WITH KEY crossplantconfigurableproduct = ls_prod-crossplantconfigurableproduct
                   valuation_area                = CONV z_i_ret_priceplan_stockdata-valuation_area( <fs_item>-plant )
          INTO ls_pg.
        IF sy-subrc = 0.
          lv_currency = ls_pg-currency.
          lv_price = COND decfloat34(
                      WHEN ls_pg-price_control_indicator = 'S' AND ls_pg-standard_price IS NOT INITIAL THEN ls_pg-standard_price
                      WHEN ls_pg-price_control_indicator = 'V' AND ls_pg-moving_price   IS NOT INITIAL THEN ls_pg-moving_price
                      ELSE ls_pg-salk3 ). "fallback: aggregated inventory value
          lv_cost  = lv_price.
        ENDIF.
      ENDIF.

      " If FM returns unit retail prices:
      lv_full_unit  = <fs_item>-final_price.            " full price per unit
      lv_promo_unit = <fs_item>-current_sales_price.    " promo price per unit
      lv_orig_retail = CONV decfloat34( <fs_item>-stock ) * lv_full_unit.
      lv_disc_retail = CONV decfloat34( <fs_item>-stock ) * lv_promo_unit.

      "Compose temp output
      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<fs_res>).
      <fs_res>-eventid = lv_event_id.
      <fs_res>-season  = ls_season-season.
      <fs_res>-phase   = ls_season-season_collection.

      " CHANGE: do not count here; will compute distinct counts later
      <fs_res>-linesonoffer = 0.

      <fs_res>-stockunitsofoffer          = <fs_item>-stock.
      <fs_res>-stockcostofoffer           = lv_cost.
      <fs_res>-originalretailofofferstock = lv_orig_retail. "<fs_item>-final_price.
      <fs_res>-discretailofofferstock     = <fs_item>-current_sales_price.
      IF <fs_res>-originalretailofofferstock > 0.
        <fs_res>-averagediscount = ( <fs_res>-discretailofofferstock / <fs_res>-originalretailofofferstock ) - 1.
        <fs_res>-offermargin     = ( <fs_res>-originalretailofofferstock - <fs_res>-stockcostofoffer ) / <fs_res>-originalretailofofferstock.
      ENDIF.
      <fs_res>-mindiscount            = <fs_item>-perc_change_curr_price.
      <fs_res>-maxdiscount            = <fs_item>-perc_change_curr_price.
      <fs_res>-nooflinesatmaxdiscount = 0.
      <fs_res>-percentofofferatmaxdis = 0.
      <fs_res>-totalstockcost         = <fs_res>-stockcostofoffer.
      <fs_res>-preofferretailstock    = <fs_res>-originalretailofofferstock.
      <fs_res>-preofferstockmargin    = 0.
      <fs_res>-newretailstock         = <fs_res>-discretailofofferstock.
      IF <fs_res>-newretailstock > 0.
        <fs_res>-newstockmargin = ( <fs_res>-newretailstock - <fs_res>-stockcostofoffer ) / <fs_res>-newretailstock.
      ENDIF.
      <fs_res>-currentpriceprecentage = <fs_item>-perc_change_curr_price.
      <fs_res>-initialpriceprecentage = <fs_item>-perc_change_initial_price.

      " NEW: collect distinct (season, material)
      IF ls_season-season IS NOT INITIAL.
        INSERT VALUE ty_season_mat(
                 season   = ls_season-season
                 material = CONV z_i_ret_priceplan_seasondata-material( <fs_item>-material )
               )
               INTO TABLE lt_season_mat.
      ENDIF.

    ENDLOOP.

    "======================================================================
    " 10) Aggregate by season
    "     linesonoffer = distinct count of materials per season
    "======================================================================
    DATA lt_result TYPE STANDARD TABLE OF z_a_ret_priceplan_season WITH EMPTY KEY.

    LOOP AT lt_result_tmp INTO DATA(ls_data)
         GROUP BY ls_data-season INTO DATA(lv_season_key).

      DATA(lv_max_curr_pct) = REDUCE decfloat34(
        INIT max_val = CONV decfloat34( 0 )
        FOR <m> IN GROUP lv_season_key
        NEXT max_val = COND #( WHEN <m>-currentpriceprecentage > max_val
                               THEN <m>-currentpriceprecentage ELSE max_val ) ).

      " Distinct material count for this season
      DATA(lv_lines_distinct) = REDUCE i(
        INIT cnt = 0
        FOR <sm> IN lt_season_mat WHERE ( season = lv_season_key )
        NEXT cnt = cnt + 1 ).

      DATA(ls_summary) = REDUCE z_a_ret_priceplan_season(
        INIT summary = VALUE z_a_ret_priceplan_season( season = lv_season_key )
        FOR <m> IN GROUP lv_season_key
        NEXT
          " Do not sum linesonoffer here; will set from lv_lines_distinct
          summary-linesonoffer               = summary-linesonoffer
          summary-stockunitsofoffer          = summary-stockunitsofoffer          + <m>-stockunitsofoffer
          summary-stockcostofoffer           = summary-stockcostofoffer           + <m>-stockcostofoffer
          summary-originalretailofofferstock = summary-originalretailofofferstock + <m>-originalretailofofferstock
          summary-discretailofofferstock     = summary-discretailofofferstock     + <m>-discretailofofferstock
          summary-averagediscount            = summary-averagediscount            + <m>-averagediscount
          summary-totalstockcost             = summary-totalstockcost             + <m>-totalstockcost
          summary-preofferretailstock        = summary-preofferretailstock        + <m>-preofferretailstock
          summary-newretailstock             = summary-newretailstock             + <m>-newretailstock
          summary-maxdiscount                = COND #( WHEN <m>-currentpriceprecentage > summary-maxdiscount
                                                      THEN <m>-currentpriceprecentage ELSE summary-maxdiscount )
          summary-mindiscount                = COND #( WHEN <m>-currentpriceprecentage < summary-mindiscount
                                                      THEN <m>-currentpriceprecentage ELSE summary-mindiscount )
          summary-nooflinesatmaxdiscount     = COND #( WHEN <m>-currentpriceprecentage = lv_max_curr_pct
                                                      THEN summary-nooflinesatmaxdiscount + 1
                                                      ELSE summary-nooflinesatmaxdiscount )
      ).

      " Set linesonoffer to distinct material count
      ls_summary-linesonoffer = lv_lines_distinct.

      APPEND ls_summary TO lt_result.
    ENDLOOP.

    "======================================================================
    " 11) Total row
    "     linesonoffer = distinct count of materials overall
    "======================================================================
    DATA(lv_max_value) = REDUCE decfloat34(
       INIT max = 0
       FOR <row> IN lt_result_tmp
       NEXT max = COND #( WHEN <row>-currentpriceprecentage > max
                          THEN <row>-currentpriceprecentage ELSE max ) ).

    DATA(lv_min_value) = REDUCE decfloat34(
       INIT min = 99999
       FOR <row> IN lt_result_tmp
       NEXT min = COND #( WHEN <row>-currentpriceprecentage < min
                          THEN <row>-currentpriceprecentage ELSE min ) ).

    DATA(lv_max_count) = REDUCE i(
       INIT count = 0
       FOR <row> IN lt_result_tmp WHERE ( currentpriceprecentage = lv_max_value )
       NEXT count = count + 1 ).

    " Build overall distinct material set from lt_items_all
    DATA lt_materials TYPE HASHED TABLE OF z_i_ret_priceplan_stockdata-matnr WITH UNIQUE KEY table_line.
    LOOP AT lt_items_all INTO DATA(ls_item_all).
      INSERT CONV z_i_ret_priceplan_stockdata-matnr( ls_item_all-material ) INTO TABLE lt_materials.
    ENDLOOP.
    DATA(lv_lines_total) = lines( lt_materials ).

    INSERT VALUE #(
       eventid                    = lv_event_id
       season                     = 'Total'
       linesonoffer               = lv_lines_total
       stockunitsofoffer          = REDUCE i(          INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-stockunitsofoffer )
       stockcostofoffer           = REDUCE decfloat34( INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-stockcostofoffer )
       originalretailofofferstock = REDUCE decfloat34( INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-originalretailofofferstock )
       discretailofofferstock     = REDUCE decfloat34( INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-discretailofofferstock )
       totalstockcost             = REDUCE decfloat34( INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-totalstockcost )
       preofferretailstock        = REDUCE decfloat34( INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-preofferretailstock )
       newretailstock             = REDUCE decfloat34( INIT sum = 0 FOR <r> IN lt_result NEXT sum = sum + <r>-newretailstock )
       nooflinesatmaxdiscount     = lv_max_count
       mindiscount                = lv_min_value
       maxdiscount                = lv_max_value
    )
    INTO lt_result INDEX 1.

    "======================================================================
    " 12) Map to RAP response
    "======================================================================
    DATA(lv_reporting_currency) = CONV waers( 'AED' ). "Parameterize if needed

    IF lt_result IS NOT INITIAL.
      DATA(lt_sorted) = lt_result.
      SORT lt_sorted BY linesonoffer DESCENDING.
      DATA(ls_out) = lt_sorted[ 1 ].
    ENDIF.

*    LOOP AT lt_result INTO DATA(ls_out).
    IF sy-tabix = 1 AND ls_out-originalretailofofferstock > 0.
      ls_out-averagediscount = ( ls_out-discretailofofferstock / ls_out-originalretailofofferstock ) - 1.
      ls_out-offermargin     = ( ls_out-originalretailofofferstock - ls_out-stockcostofoffer ) / ls_out-originalretailofofferstock.
    ENDIF.

    APPEND VALUE #(
      %tky   = keys[ 1 ]-%tky
      %param = VALUE #(
        eventid                    = lv_event_id
        linesonoffer               = ls_out-linesonoffer
        stockunitsofoffer          = ls_out-stockunitsofoffer
        stockcostofoffer           = ls_out-stockcostofoffer
        originalretailofofferstock = ls_out-originalretailofofferstock
        discretailofofferstock     = ls_out-discretailofofferstock
        averagediscount            = ls_out-averagediscount
        offermargin                = ls_out-offermargin
        mindiscount                = ls_out-mindiscount
        maxdiscount                = ls_out-maxdiscount
        nooflinesatmaxdiscount     = ls_out-nooflinesatmaxdiscount
        percentofofferatmaxdis     = ls_out-percentofofferatmaxdis
        totalstockcost             = ls_out-totalstockcost
        preofferretailstock        = ls_out-preofferretailstock
        preofferstockmargin        = ls_out-preofferstockmargin
        newretailstock             = ls_out-newretailstock
        newstockmargin             = ls_out-newstockmargin
        reportingcurrency          = lv_reporting_currency
      )
    ) TO result.
*    ENDLOOP.
  ENDMETHOD.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  "Brand Report

  METHOD get_brand_data.
    "---------------------------------------------------------------------------
    " Get Brand Level Data (RANGE-based selects + standard tables + binary search)
    "---------------------------------------------------------------------------

    " --- Declarations (DDIC types; Option B) -------------------------------
    DATA: lt_header       TYPE z_r_ret_priceheader,
          lt_result       TYPE STANDARD TABLE OF z_a_ret_priceplan_brand WITH EMPTY KEY,
          lt_result_tmp   TYPE STANDARD TABLE OF z_a_ret_priceplan_brand WITH EMPTY KEY,
          lt_items        TYPE STANDARD TABLE OF zst_ppd_det_item_sty WITH EMPTY KEY,
          lt_items_tmp    TYPE STANDARD TABLE OF zst_ppd_det_item_sty_cpy WITH EMPTY KEY,
          lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid,
          lv_event_id     TYPE zeventid.

    " Ranges
    DATA: lr_eventids     TYPE RANGE OF zeventid,
          lr_mat          TYPE RANGE OF matnr,
          lr_plants       TYPE RANGE OF werks_d,
          lr_generic      TYPE RANGE OF matnr,
          lr_brands       TYPE RANGE OF wrf_brand_id,
          lr_var_products TYPE RANGE OF matnr.

    " Prices
    DATA: lt_price            TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY,
          lt_price_varient    TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY,
          lt_price_varienttmp TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY.

    " --- Pick priceplan id from keys ---------------------------------------
    lr_eventids = VALUE #( FOR key IN keys ( sign = 'I' option = 'EQ' low = key-eventid ) ).
    IF lr_eventids IS INITIAL.
      RETURN.
    ENDIF.

    " --- Get distinct priceplans for event ids ------------------------------
    SELECT DISTINCT priceplan, eventid
      FROM z_i_ret_markdownevntitm
      WHERE eventid IN @lr_eventids
        AND priceplan IS NOT INITIAL
      INTO TABLE @DATA(lt_price_plans).

    IF lt_price_plans IS INITIAL.
      RETURN.
    ENDIF.

    " Keep the first event id (used in final mapping)
    lv_event_id = lt_price_plans[ 1 ]-eventid.

    " --- Fetch items via FM for each priceplan ------------------------------
    LOOP AT lt_price_plans INTO DATA(lv_event).
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = lv_event-priceplan
        TABLES
          et_items        = lt_items.
    ENDLOOP.

    IF lt_items IS INITIAL.
      RETURN.
    ENDIF.

    " --- Working copy & de-dup by material+plant ----------------------------
    lt_items_tmp = CORRESPONDING #( lt_items ).
    SORT lt_items_tmp BY material plant.
    DELETE ADJACENT DUPLICATES FROM lt_items_tmp COMPARING material plant.

    " --- Build RANGE tables: material, plant, generic -----------------------
    DATA lt_mat_sorted    TYPE STANDARD TABLE OF matnr   WITH EMPTY KEY.
    DATA lt_plants_sorted TYPE STANDARD TABLE OF werks_d WITH EMPTY KEY.
    DATA lt_generic_sorted TYPE STANDARD TABLE OF matnr  WITH EMPTY KEY.

    lt_mat_sorted     = VALUE #( FOR it IN lt_items_tmp ( it-material ) ).
    SORT lt_mat_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_mat_sorted COMPARING ALL FIELDS.

    lt_plants_sorted  = VALUE #( FOR it IN lt_items_tmp ( it-plant ) ).
    SORT lt_plants_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_plants_sorted COMPARING ALL FIELDS.

    lt_generic_sorted = VALUE #( FOR it IN lt_items_tmp WHERE ( product_category = '01' ) ( it-material ) ).
    SORT lt_generic_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_generic_sorted COMPARING ALL FIELDS.

    lr_mat     = VALUE #( FOR m  IN lt_mat_sorted     ( sign = 'I' option = 'EQ' low = m  ) ).
    lr_plants  = VALUE #( FOR p  IN lt_plants_sorted  ( sign = 'I' option = 'EQ' low = p  ) ).
    lr_generic = VALUE #( FOR g  IN lt_generic_sorted ( sign = 'I' option = 'EQ' low = g  ) ).

    " --- Product master (normal items) --------------------------------------
    SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      WHERE product IN @lr_mat
      INTO TABLE @DATA(lt_product).
    SORT lt_product BY product.

    " --- Product master for variants (mapping to plants) --------------------
    SELECT p~product,
           p~brand,
           p~productcategory,
           ppd~plant,
           p~crossplantconfigurableproduct
      FROM i_product AS p
      INNER JOIN z_a_ret_priceplan_plantdata AS ppd
        ON ppd~product = p~product
      WHERE p~crossplantconfigurableproduct IN @lr_generic
        AND ppd~plant IN @lr_plants
      INTO TABLE @DATA(lt_product_varientcpy).
    SORT lt_product_varientcpy BY product plant.

    " --- Brand text (range from discovered brands) --------------------------
    " Keep your declarations (be careful with duplicates)
    DATA lt_brands_unique1 TYPE STANDARD TABLE OF wrf_brand_id WITH EMPTY KEY.
    DATA lt_brands_unique2 TYPE STANDARD TABLE OF wrf_brand_id WITH EMPTY KEY.

    " Explicit type in VALUE to avoid inference problems
    lt_brands_unique1 = VALUE #(
      FOR p1 IN lt_product
      ( CONV wrf_brand_id( p1-brand ) )
    ).

    lt_brands_unique2 = VALUE #(
      FOR v IN lt_product_varientcpy
      ( CONV wrf_brand_id( v-brand ) )
    ).

    " Merge into a STANDARD TABLE first to avoid duplicate-key exceptions
    DATA lt_brands_all TYPE STANDARD TABLE OF wrf_brand_id WITH EMPTY KEY.
    APPEND LINES OF lt_brands_unique1 TO lt_brands_all.
    APPEND LINES OF lt_brands_unique2 TO lt_brands_all.
    SORT lt_brands_all.
    DELETE ADJACENT DUPLICATES FROM lt_brands_all COMPARING table_line.

    lr_brands = VALUE #(
      FOR b IN lt_brands_all
      ( sign = 'I' option = 'EQ' low = b )
    ).

    SELECT brand, brandname
      FROM i_brandtext
      WHERE brand IN @lr_brands
        AND language = @sy-langu
      INTO TABLE @DATA(lt_brand).
    SORT lt_brand BY brand.

    " --- Prices: normal items (matnr + plant) --------------------------------
    SELECT *
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr IN @lr_mat
        AND valuation_area IN @lr_plants
      INTO TABLE @lt_price.
    SORT lt_price BY matnr valuation_area productcategory.

    " --- Prices: variant items (product + plant -> aggregate to generic) ----
    DATA lt_var_products TYPE STANDARD TABLE OF matnr WITH EMPTY KEY.
    lt_var_products    = VALUE #( FOR v IN lt_product_varientcpy ( v-product ) ).
    lr_var_products    = VALUE #( FOR vp IN lt_var_products ( sign = 'I' option = 'EQ' low = vp ) ).

    DATA: lv_price  TYPE stprs,
          lv_price1 TYPE stprs.

    SELECT *
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr IN @lr_var_products
        AND valuation_area IN @lr_plants
      INTO TABLE @lt_price_varient.

    " Aggregate variant price data based on CrossPlantConfigurableProduct (generic material)
    SORT lt_price_varient BY crossplantconfigurableproduct valuation_area.
    CLEAR lt_price_varienttmp.

    LOOP AT lt_price_varient INTO DATA(ls_material)
      GROUP BY ( key_generic = ls_material-crossplantconfigurableproduct
                 key_valarea = ls_material-valuation_area ) INTO DATA(lv_group_key).

      DATA(ls_aggregated) = VALUE z_i_ret_priceplan_stockdata(
        crossplantconfigurableproduct = lv_group_key-key_generic
        valuation_area                = lv_group_key-key_valarea
      ).

      LOOP AT GROUP lv_group_key INTO DATA(ls_group_member).
        ls_aggregated-salk3                  += ls_group_member-salk3.
        ls_aggregated-lbkum                  += ls_group_member-lbkum.
        ls_aggregated-moving_price           += ls_group_member-moving_price.
        ls_aggregated-standard_price         += ls_group_member-standard_price.
        ls_aggregated-price_control_indicator = COND #(
          WHEN ls_aggregated-price_control_indicator IS INITIAL
          THEN ls_group_member-price_control_indicator
          ELSE ls_aggregated-price_control_indicator ).
        ls_aggregated-currency               = ls_group_member-currency.
        ls_aggregated-productcategory        = ls_group_member-productcategory.
        ls_aggregated-site                   = ls_group_member-site.
        ls_aggregated-baseunit               = ls_group_member-baseunit.
        ls_aggregated-bwtar                  = ls_group_member-bwtar.
        ls_aggregated-lvorm                  = ls_group_member-lvorm.
      ENDLOOP.

      APPEND ls_aggregated TO lt_price_varienttmp.
    ENDLOOP.

    " Merge aggregated variant price data to the price table
    APPEND LINES OF lt_price_varienttmp TO lt_price.
    SORT lt_price BY matnr valuation_area productcategory
                     crossplantconfigurableproduct. " for both normal & generic lookups

    " --- Assign brand and brand text to items --------------------------------
    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
      READ TABLE lt_product INTO DATA(ls_product)
           WITH KEY product = <lf_item_tmp>-material
           BINARY SEARCH.
      IF sy-subrc = 0.
        <lf_item_tmp>-brand            = ls_product-brand.
        <lf_item_tmp>-product_category = ls_product-productcategory.
      ENDIF.

      READ TABLE lt_brand INTO DATA(ls_brand)
           WITH KEY brand = <lf_item_tmp>-brand
           BINARY SEARCH.
      IF sy-subrc = 0.
        <lf_item_tmp>-brand_txt = ls_brand-brandname.
      ENDIF.
    ENDLOOP.
    UNASSIGN <lf_item_tmp>.

    " --- Compute line-level prices & metrics ---------------------------------
    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp1>).
      " Category '00' (normal items) -> use matnr + plant
      IF <lf_item_tmp1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price)
             WITH KEY matnr           = <lf_item_tmp1>-material
                      valuation_area  = <lf_item_tmp1>-plant
                      productcategory = '00'
             BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            lv_price = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ELSEIF ls_price-lbkum > 0 AND ls_price-salk3 IS NOT INITIAL.
            lv_price = ls_price-salk3 / ls_price-lbkum. " fallback avg price
          ELSE.
            lv_price = 0.
          ENDIF.
        ENDIF.
      ENDIF.

      " Category '01' (variant items) -> use generic material + plant
      IF <lf_item_tmp1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1)
             WITH KEY crossplantconfigurableproduct = <lf_item_tmp1>-material
                      valuation_area                = <lf_item_tmp1>-plant
                      " Adjust if your variant rows carry a specific productcategory code:
                      productcategory               = '02'
             BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_price1-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            lv_price1 = ls_price1-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price1 = ls_price1-moving_price.
          ELSEIF ls_price1-lbkum > 0 AND ls_price1-salk3 IS NOT INITIAL.
            lv_price1 = ls_price1-salk3 / ls_price1-lbkum. " fallback avg price
          ELSE.
            lv_price1 = 0.
          ENDIF.
          " If variant stock cost should be total (salk3), uncomment:
          " lv_price1 = ls_price1-salk3.
        ENDIF.
      ENDIF.

      " Remove leading zeros if you really need (ensure correct variable)
      lv_priceplan_id = lv_event_id.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<lf_result_tmp>).
      IF <lf_result_tmp> IS ASSIGNED.
        <lf_result_tmp>-eventid              = lv_priceplan_id.
        <lf_result_tmp>-brand                = <lf_item_tmp1>-brand_txt.
        <lf_result_tmp>-linesonoffer         = 1.
        <lf_result_tmp>-stockunitsofoffer    = <lf_item_tmp1>-stock.

        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE. " '01' variant
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            " Stock cost either stock * unit price or pre-aggregated salk3 (see note above)
            <lf_result_tmp>-stockcostofoffer = <lf_item_tmp1>-stock * lv_price1.
          ENDIF.
        ENDIF.

        " Retail amounts (as per your original fields)
        <lf_result_tmp>-originalretailofofferstock = <lf_item_tmp1>-final_price.
        <lf_result_tmp>-discretailofofferstock     = <lf_item_tmp1>-current_sales_price.

        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-averagediscount =
            ( <lf_result_tmp>-discretailofofferstock / <lf_result_tmp>-originalretailofofferstock ) - 1.
          <lf_result_tmp>-offermargin =
            ( <lf_result_tmp>-originalretailofofferstock - <lf_result_tmp>-stockcostofoffer )
            / <lf_result_tmp>-originalretailofofferstock.
        ENDIF.

        <lf_result_tmp>-mindiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-maxdiscount = <lf_item_tmp1>-perc_change_curr_price.

        " You left some fields blank originally; keeping same behavior
        <lf_result_tmp>-nooflinesatmaxdiscount = 0.
        <lf_result_tmp>-percentofofferatmaxdis  = 0.

        " Totals align to stock cost fields in final mapping
        <lf_result_tmp>-totalstockcost      = <lf_result_tmp>-stockcostofoffer.
        <lf_result_tmp>-preofferretailstock = <lf_result_tmp>-originalretailofofferstock.

        " New retail stock and margin
        DATA(lv_new_retail) = <lf_result_tmp>-originalretailofofferstock
                              - ( <lf_result_tmp>-originalretailofofferstock - <lf_result_tmp>-discretailofofferstock ).
        <lf_result_tmp>-newretailstock = lv_new_retail.

        DATA(lv_newstock_num)   = lv_new_retail - <lf_result_tmp>-stockcostofoffer.
        DATA(lv_newstock_denom) = lv_new_retail.
        <lf_result_tmp>-newstockmargin = COND #(
          WHEN lv_newstock_denom IS NOT INITIAL
          THEN lv_newstock_num / lv_newstock_denom
          ELSE 0 ).

        " Additional percentages
        <lf_result_tmp>-currentpriceprecentage  = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-initialpriceprecentage  = <lf_item_tmp1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <lf_item_tmp1>, <lf_result_tmp>.

    " =======================================================================
    " PATCH ADDITION: compute distinct material count per brand
    " Build distinct (brand_txt, material) pairs from lt_items_tmp
    " =======================================================================
    TYPES: BEGIN OF ty_brand_mat,
             brand_txt TYPE zst_ppd_det_item_sty_cpy-brand_txt,
             material  TYPE zst_ppd_det_item_sty_cpy-material,
           END OF ty_brand_mat.
    DATA lt_brand_mat TYPE STANDARD TABLE OF ty_brand_mat WITH EMPTY KEY.

    lt_brand_mat = VALUE #( FOR it IN lt_items_tmp ( brand_txt = it-brand_txt material = it-material ) ).

    " De-dup at pair level (distinct material per brand)
    SORT lt_brand_mat BY brand_txt material.
    DELETE ADJACENT DUPLICATES FROM lt_brand_mat COMPARING brand_txt material.

    " --- Aggregate data by brand (and compute % at max correctly) -----------
    LOOP AT lt_result_tmp INTO DATA(ls_data)
      GROUP BY ls_data-brand INTO DATA(lv_brand_key).

      " Max & min discount in this brand group
      DATA(lv_max_disc) = REDUCE z_a_ret_priceplan_brand-currentpriceprecentage(
        INIT max_val = CONV z_a_ret_priceplan_brand-currentpriceprecentage( 0 )
        FOR <member> IN GROUP lv_brand_key
        NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                               THEN <member>-currentpriceprecentage ELSE max_val ) ).

      DATA(lv_min_disc) = REDUCE z_a_ret_priceplan_brand-currentpriceprecentage(
        INIT min_val = CONV z_a_ret_priceplan_brand-currentpriceprecentage( 99999 )
        FOR <member> IN GROUP lv_brand_key
        NEXT min_val = COND #( WHEN <member>-currentpriceprecentage < min_val
                               THEN <member>-currentpriceprecentage ELSE min_val ) ).

      " Sums for % of offer at max discount
      DATA(lv_sum_cost_all) = REDUCE z_a_ret_priceplan_season-currentpriceprecentage(
        INIT s = 0
        FOR <member> IN GROUP lv_brand_key
        NEXT s = s + <member>-stockcostofoffer ).

      DATA(lv_sum_cost_at_max) = REDUCE z_a_ret_priceplan_season-stockcostofoffer(
        INIT s = 0
        FOR <member> IN GROUP lv_brand_key
        NEXT s = COND #( WHEN <member>-currentpriceprecentage = lv_max_disc
                         THEN s + <member>-stockcostofoffer ELSE s ) ).

      " Aggregate summary (keep original sums; do NOT add +1 for linesonoffer here)
      DATA(ls_brand_summary) = REDUCE z_a_ret_priceplan_brand(
        INIT summary = VALUE z_a_ret_priceplan_brand( brand = lv_brand_key )
        FOR <member> IN GROUP lv_brand_key
        NEXT
          summary-stockunitsofoffer           = summary-stockunitsofoffer           + <member>-stockunitsofoffer
          summary-stockcostofoffer            = summary-stockcostofoffer            + <member>-stockcostofoffer
          summary-originalretailofofferstock  = summary-originalretailofofferstock  + <member>-originalretailofofferstock
          summary-discretailofofferstock      = summary-discretailofofferstock      + <member>-discretailofofferstock
          summary-averagediscount             = summary-averagediscount             + <member>-averagediscount
          summary-totalstockcost              = summary-totalstockcost              + <member>-totalstockcost
          summary-preofferretailstock         = summary-preofferretailstock         + <member>-preofferretailstock
          summary-newretailstock              = summary-newretailstock              + <member>-newretailstock
          summary-maxdiscount                 = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                                       THEN <member>-currentpriceprecentage ELSE summary-maxdiscount )
          summary-mindiscount                 = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                                       THEN <member>-currentpriceprecentage ELSE summary-mindiscount )
          summary-nooflinesatmaxdiscount      = COND #( WHEN <member>-currentpriceprecentage = lv_max_disc
                                                       THEN summary-nooflinesatmaxdiscount + 1
                                                       ELSE summary-nooflinesatmaxdiscount )
          summary-percentofofferatmaxdis      = COND #( WHEN lv_sum_cost_all > 0
                                                       THEN lv_sum_cost_at_max / lv_sum_cost_all
                                                       ELSE 0 ) ).

      " --- Assign the distinct material count to linesonoffer ----------------
      DATA(lv_distinct_mat_count) = REDUCE i(
        INIT cnt = 0
        FOR <bm> IN lt_brand_mat WHERE ( brand_txt = lv_brand_key )
        NEXT cnt = cnt + 1 ).

      ls_brand_summary-linesonoffer = lv_distinct_mat_count.

      " Compute new stock margin for the aggregated row (unchanged)
      DATA(lv_new_num)   = ls_brand_summary-newretailstock - ls_brand_summary-stockcostofoffer.
      DATA(lv_new_denom) = ls_brand_summary-newretailstock.
      ls_brand_summary-newstockmargin = COND #( WHEN lv_new_denom > 0 THEN lv_new_num / lv_new_denom ELSE 0 ).

      APPEND ls_brand_summary TO lt_result.
    ENDLOOP.

    " --- Total row -----------------------------------------------------------
    DATA(lv_max_value) = REDUCE i(
      INIT max = 0
      FOR <row> IN lt_result_tmp
      NEXT max = COND #( WHEN <row>-currentpriceprecentage > max THEN <row>-currentpriceprecentage ELSE max ) ).

    DATA(lv_min_value) = REDUCE i(
      INIT min = 99999
      FOR <row> IN lt_result_tmp
      NEXT min = COND #( WHEN <row>-currentpriceprecentage < min THEN <row>-currentpriceprecentage ELSE min ) ).

    DATA(lv_max_count) = REDUCE i(
      INIT count = 0
      FOR <row> IN lt_result_tmp WHERE ( currentpriceprecentage = lv_max_value )
      NEXT count = count + 1 ).

    INSERT VALUE #(
      eventid                    = lv_event_id
      brand                      = 'Total'
      linesonoffer               = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-linesonoffer )
      stockunitsofoffer          = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-stockunitsofoffer )
      stockcostofoffer           = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-stockcostofoffer )
      originalretailofofferstock = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-originalretailofofferstock )
      discretailofofferstock     = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-discretailofofferstock )
      totalstockcost             = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-totalstockcost )
      preofferretailstock        = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-preofferretailstock )
      newretailstock             = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-newretailstock )
      nooflinesatmaxdiscount     = lv_max_count
      mindiscount                = lv_min_value
      maxdiscount                = lv_max_value
    ) INTO lt_result INDEX 1.

    " Recompute average discount & offer margin for the Total row (index 1)
    READ TABLE lt_result INTO DATA(ls_total) INDEX 1.
    IF sy-subrc = 0 AND ls_total-originalretailofofferstock IS NOT INITIAL.
      ls_total-averagediscount =
        ( ls_total-discretailofofferstock / ls_total-originalretailofofferstock ) - 1.
      ls_total-offermargin =
        ( ls_total-originalretailofofferstock - ls_total-stockcostofoffer )
        / ls_total-originalretailofofferstock.

      " Recalculate new stock margin for total
      DATA(lv_tot_new_num)   = ls_total-newretailstock - ls_total-stockcostofoffer.
      DATA(lv_tot_new_denom) = ls_total-newretailstock.
      ls_total-newstockmargin = COND #( WHEN lv_tot_new_denom > 0 THEN lv_tot_new_num / lv_tot_new_denom ELSE 0 ).

      " Update table entry
      MODIFY lt_result FROM ls_total INDEX 1.
    ENDIF.

    " --- Prepare final result (payload) -------------------------------------
    LOOP AT lt_result INTO DATA(ls_result_row).
      APPEND VALUE #(
        %tky   = keys[ 1 ]-%tky
        %param = VALUE #(
          eventid                    = lv_event_id
          brand                      = ls_result_row-brand
          linesonoffer               = ls_result_row-linesonoffer
          stockunitsofoffer          = ls_result_row-stockunitsofoffer
          stockcostofoffer           = ls_result_row-stockcostofoffer
          originalretailofofferstock = ls_result_row-originalretailofofferstock
          discretailofofferstock     = ls_result_row-discretailofofferstock
          averagediscount            = ls_result_row-averagediscount
          offermargin                = ls_result_row-offermargin
          mindiscount                = ls_result_row-mindiscount
          maxdiscount                = ls_result_row-maxdiscount
          nooflinesatmaxdiscount     = ls_result_row-nooflinesatmaxdiscount
          percentofofferatmaxdis     = ls_result_row-percentofofferatmaxdis
          totalstockcost             = ls_result_row-stockcostofoffer
          preofferretailstock        = ls_result_row-originalretailofofferstock
          preofferstockmargin        = ls_result_row-preofferstockmargin
          newretailstock             = ls_result_row-newretailstock
          newstockmargin             = ls_result_row-newstockmargin
          reportingcurrency          = 'AED' ) ) TO result.
    ENDLOOP.

  ENDMETHOD.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  "Season Report

  METHOD get_season_data.
    "---------------------------------------------------------------------------
    " Get Season Level Data (optimized: RANGE-based selects + std tables + bsearch)
    "---------------------------------------------------------------------------

    " --- Declarations ---------------------------------------------------------
    DATA: lt_header       TYPE z_r_ret_priceheader,
          lt_result       TYPE STANDARD TABLE OF z_a_ret_priceplan_season WITH EMPTY KEY,
          lt_result_tmp   TYPE STANDARD TABLE OF z_a_ret_priceplan_season WITH EMPTY KEY,
          lt_items        TYPE STANDARD TABLE OF zst_ppd_det_item_sty WITH EMPTY KEY,
          lt_items_tmp    TYPE STANDARD TABLE OF zst_ppd_det_item_sty_cpy WITH EMPTY KEY,
          lv_event_id     TYPE zeventid,
          lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid.

    " Ranges
    DATA: lr_eventids TYPE RANGE OF zeventid,
          lr_mat      TYPE RANGE OF matnr,
          lr_plants   TYPE RANGE OF werks_d,
          lr_generic  TYPE RANGE OF matnr.

    " Prices
    DATA: lt_price         TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY,
          lt_price_var     TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY,
          lt_price_var_tmp TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY.

    " --- Pick event ids from keys --------------------------------------------
    lr_eventids = VALUE #( FOR key IN keys ( sign = 'I' option = 'EQ' low = key-eventid ) ).
    IF lr_eventids IS INITIAL.
      RETURN.
    ENDIF.

    " --- Distinct priceplans for event ids -----------------------------------
    SELECT DISTINCT priceplan, eventid
      FROM z_i_ret_markdownevntitm
      WHERE eventid IN @lr_eventids
        AND priceplan IS NOT INITIAL
      INTO TABLE @DATA(lt_price_plans).

    IF lt_price_plans IS INITIAL.
      RETURN.
    ENDIF.

    " Keep the first event id (used in final mapping)
    lv_event_id = lt_price_plans[ 1 ]-eventid.

    " --- Fetch items via FM for each priceplan --------------------------------
    LOOP AT lt_price_plans INTO DATA(ls_evt).
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = ls_evt-priceplan
        TABLES
          et_items        = lt_items.
    ENDLOOP.

    IF lt_items IS INITIAL.
      RETURN.
    ENDIF.

    " --- Working copy & de-dup by material+plant ------------------------------
    lt_items_tmp = CORRESPONDING #( lt_items ).
    SORT lt_items_tmp BY material plant.
    DELETE ADJACENT DUPLICATES FROM lt_items_tmp COMPARING material plant.

    " --- Build RANGE tables: material, plant, generic -------------------------
    DATA lt_mat_sorted     TYPE STANDARD TABLE OF matnr   WITH EMPTY KEY.
    DATA lt_plants_sorted  TYPE STANDARD TABLE OF werks_d WITH EMPTY KEY.
    DATA lt_generic_sorted TYPE STANDARD TABLE OF matnr   WITH EMPTY KEY.

    lt_mat_sorted     = VALUE #( FOR it IN lt_items_tmp ( it-material ) ).
    SORT lt_mat_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_mat_sorted COMPARING ALL FIELDS.

    lt_plants_sorted  = VALUE #( FOR it IN lt_items_tmp ( it-plant ) ).
    SORT lt_plants_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_plants_sorted COMPARING ALL FIELDS.

    lt_generic_sorted = VALUE #( FOR it IN lt_items_tmp WHERE ( product_category = '01' ) ( it-material ) ).
    SORT lt_generic_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_generic_sorted COMPARING ALL FIELDS.

    lr_mat     = VALUE #( FOR m IN lt_mat_sorted     ( sign = 'I' option = 'EQ' low = m ) ).
    lr_plants  = VALUE #( FOR p IN lt_plants_sorted  ( sign = 'I' option = 'EQ' low = p ) ).
    lr_generic = VALUE #( FOR g IN lt_generic_sorted ( sign = 'I' option = 'EQ' low = g ) ).

    " --- Product master: normal items -----------------------------------------
    SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      WHERE product IN @lr_mat
      INTO TABLE @DATA(lt_product).
    SORT lt_product BY product.

    " --- Product master for variants: generic-to-plant mapping -----------------
    SELECT p~product,
           p~productcategory,
           p~crossplantconfigurableproduct,
           ppd~plant
      FROM i_product AS p
      INNER JOIN z_a_ret_priceplan_plantdata AS ppd
        ON ppd~product = p~product
      WHERE p~crossplantconfigurableproduct IN @lr_generic
        AND ppd~plant IN @lr_plants
      INTO TABLE @DATA(lt_product_var_map).
    SORT lt_product_var_map BY product plant.

    " --- Season data for materials --------------------------------------------
    SELECT material, season, season_collection
      FROM z_i_ret_priceplan_seasondata
      WHERE material IN @lr_mat
      INTO TABLE @DATA(lt_season).
    SORT lt_season BY material.

    " --- Prices: normal items (matnr + plant) ---------------------------------
    SELECT *
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr          IN @lr_mat
        AND valuation_area IN @lr_plants
      INTO TABLE @lt_price.
    SORT lt_price BY matnr valuation_area productcategory.

    " --- Prices: variant items (product + plant) -------------------------------
    DATA lt_var_products TYPE STANDARD TABLE OF matnr WITH EMPTY KEY.
    lt_var_products = VALUE #( FOR v IN lt_product_var_map ( v-product ) ).
    DATA lr_var_products TYPE RANGE OF matnr.
    lr_var_products = VALUE #( FOR vp IN lt_var_products ( sign = 'I' option = 'EQ' low = vp ) ).

    SELECT *
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr          IN @lr_var_products
        AND valuation_area IN @lr_plants
      INTO TABLE @lt_price_var.

    " --- Aggregate variant price data by Generic + Plant ----------------------
    SORT lt_price_var BY crossplantconfigurableproduct valuation_area.
    CLEAR lt_price_var_tmp.

    LOOP AT lt_price_var INTO DATA(ls_var)
      GROUP BY ( key_generic = ls_var-crossplantconfigurableproduct
                 key_valarea = ls_var-valuation_area ) INTO DATA(lv_var_key).

      DATA(ls_agg_var) = VALUE z_i_ret_priceplan_stockdata(
        crossplantconfigurableproduct = lv_var_key-key_generic
        valuation_area                = lv_var_key-key_valarea ).

      LOOP AT GROUP lv_var_key INTO DATA(ls_var_member).
        ls_agg_var-salk3                   += ls_var_member-salk3.
        ls_agg_var-lbkum                   += ls_var_member-lbkum.
        ls_agg_var-moving_price            += ls_var_member-moving_price.
        ls_agg_var-standard_price          += ls_var_member-standard_price.
        ls_agg_var-price_control_indicator  = COND #(
          WHEN ls_agg_var-price_control_indicator IS INITIAL
          THEN ls_var_member-price_control_indicator
          ELSE ls_agg_var-price_control_indicator ).
        ls_agg_var-currency                = ls_var_member-currency.
        ls_agg_var-productcategory         = ls_var_member-productcategory.
        ls_agg_var-site                    = ls_var_member-site.
        ls_agg_var-baseunit                = ls_var_member-baseunit.
        ls_agg_var-bwtar                   = ls_var_member-bwtar.
        ls_agg_var-lvorm                   = ls_var_member-lvorm.
      ENDLOOP.

      APPEND ls_agg_var TO lt_price_var_tmp.
    ENDLOOP.

    " Merge aggregated variants into the price table
    APPEND LINES OF lt_price_var_tmp TO lt_price.
    SORT lt_price BY matnr valuation_area productcategory crossplantconfigurableproduct.

    " --- Assign product category via product master ---------------------------
    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<fs_item>).
      READ TABLE lt_product INTO DATA(ls_prod)
           WITH KEY product = <fs_item>-material
           BINARY SEARCH.
      IF sy-subrc = 0.
        <fs_item>-product_category = ls_prod-productcategory.
      ENDIF.
    ENDLOOP.
    UNASSIGN <fs_item>.

    " --- Compute line-level prices & metrics ----------------------------------
    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<fs_item1>).

      DATA lv_price  TYPE stprs VALUE 0.
      DATA lv_price1 TYPE stprs VALUE 0.

      " Normal items (category '00'): lookup matnr + plant
      IF <fs_item1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price)
             WITH KEY matnr          = <fs_item1>-material
                      valuation_area = <fs_item1>-plant
                      productcategory = '00'
             BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            lv_price = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ELSEIF ls_price-lbkum > 0 AND ls_price-salk3 IS NOT INITIAL.
            lv_price = ls_price-salk3 / ls_price-lbkum.
          ELSE.
            lv_price = 0.
          ENDIF.
        ENDIF.
      ENDIF.

      " Variant items (category '01'): lookup generic + plant (productcategory '02')
      IF <fs_item1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1)
             WITH KEY crossplantconfigurableproduct = <fs_item1>-material
                      valuation_area                = <fs_item1>-plant
                      productcategory               = '02'
             BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_price1-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            lv_price1 = ls_price1-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price1 = ls_price1-moving_price.
          ELSEIF ls_price1-lbkum > 0 AND ls_price1-salk3 IS NOT INITIAL.
            lv_price1 = ls_price1-salk3 / ls_price1-lbkum.
          ELSE.
            lv_price1 = 0.
          ENDIF.
          " If variant stock cost should be total salk3 instead of unit price, use:
          " lv_price1 = ls_price1-salk3.
        ENDIF.
      ENDIF.

      " Remove leading zeros if needed
      lv_priceplan_id = lv_event_id.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      " Add a working row
      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<fs_res_tmp>).
      IF <fs_res_tmp> IS ASSIGNED.
        <fs_res_tmp>-eventid = lv_priceplan_id.

        " Season mapping (material -> season, phase)
        READ TABLE lt_season INTO DATA(ls_season)
             WITH KEY material = <fs_item1>-material
             BINARY SEARCH.
        IF sy-subrc = 0.
          <fs_res_tmp>-season = ls_season-season.
          <fs_res_tmp>-phase  = ls_season-season_collection.
        ENDIF.

        " Per-line metrics
        <fs_res_tmp>-linesonoffer      = 1.
        <fs_res_tmp>-stockunitsofoffer = <fs_item1>-stock.

        IF <fs_res_tmp>-stockunitsofoffer IS NOT INITIAL.
          IF <fs_item1>-product_category = '00'.
            <fs_res_tmp>-stockcostofoffer = <fs_item1>-stock * lv_price.
          ELSE. " '01' variant
            <fs_res_tmp>-stockcostofoffer = <fs_item1>-stock * lv_price1.
          ENDIF.
        ENDIF.

        <fs_res_tmp>-originalretailofofferstock = <fs_item1>-final_price.
        <fs_res_tmp>-discretailofofferstock     = <fs_item1>-current_sales_price.

        IF <fs_res_tmp>-originalretailofofferstock IS NOT INITIAL.
          <fs_res_tmp>-averagediscount =
            ( <fs_res_tmp>-discretailofofferstock / <fs_res_tmp>-originalretailofofferstock ) - 1.
          <fs_res_tmp>-offermargin =
            ( <fs_res_tmp>-originalretailofofferstock - <fs_res_tmp>-stockcostofoffer )
            / <fs_res_tmp>-originalretailofofferstock.
        ENDIF.

        <fs_res_tmp>-mindiscount = <fs_item1>-perc_change_curr_price.
        <fs_res_tmp>-maxdiscount = <fs_item1>-perc_change_curr_price.

        " Totals align to stock cost fields in final mapping
        <fs_res_tmp>-totalstockcost      = <fs_res_tmp>-stockcostofoffer.
        <fs_res_tmp>-preofferretailstock = <fs_res_tmp>-originalretailofofferstock.

        " New retail stock and margin
        DATA(lv_new_retail) = <fs_res_tmp>-originalretailofofferstock
                              - ( <fs_res_tmp>-originalretailofofferstock - <fs_res_tmp>-discretailofofferstock ).
        <fs_res_tmp>-newretailstock = lv_new_retail.

        DATA(lv_new_num)   = lv_new_retail - <fs_res_tmp>-stockcostofoffer.
        DATA(lv_new_denom) = lv_new_retail.
        <fs_res_tmp>-newstockmargin = COND #( WHEN lv_new_denom > 0 THEN lv_new_num / lv_new_denom ELSE 0 ).

        " Additional percentages
        <fs_res_tmp>-currentpriceprecentage = <fs_item1>-perc_change_curr_price.
        <fs_res_tmp>-initialpriceprecentage = <fs_item1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <fs_item1>, <fs_res_tmp>.

    " =======================================================================
    " Distinct material count per season (like brand optimization)
    " Build distinct (season, material) pairs from lt_items_tmp + lt_season
    " =======================================================================
    TYPES: BEGIN OF ty_season_mat,
             season   TYPE z_a_ret_priceplan_season-season,
             material TYPE matnr,
           END OF ty_season_mat.
    DATA lt_season_mat TYPE STANDARD TABLE OF ty_season_mat WITH EMPTY KEY.

    " Populate season-material pairs (only materials that have a season)
    LOOP AT lt_items_tmp INTO DATA(ls_itm).
      READ TABLE lt_season INTO DATA(ls_sea)
           WITH KEY material = ls_itm-material
           BINARY SEARCH.
      IF sy-subrc = 0.
        APPEND VALUE ty_season_mat( season = ls_sea-season material = ls_itm-material ) TO lt_season_mat.
      ENDIF.
    ENDLOOP.

    " De-dup
    SORT lt_season_mat BY season material.
    DELETE ADJACENT DUPLICATES FROM lt_season_mat COMPARING season material.

    " --- Aggregate data by season --------------------------------------------
    LOOP AT lt_result_tmp INTO DATA(ls_data)
      GROUP BY ls_data-season INTO DATA(lv_season_key).

      " Max & min discount in this season group
      DATA(lv_max_disc) = REDUCE z_a_ret_priceplan_season-currentpriceprecentage(
        INIT max_val = CONV z_a_ret_priceplan_season-currentpriceprecentage( 0 )
        FOR <member> IN GROUP lv_season_key
        NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                               THEN <member>-currentpriceprecentage ELSE max_val ) ).

      DATA(lv_min_disc) = REDUCE z_a_ret_priceplan_season-currentpriceprecentage(
        INIT min_val = CONV z_a_ret_priceplan_season-currentpriceprecentage( 99999 )
        FOR <member> IN GROUP lv_season_key
        NEXT min_val = COND #( WHEN <member>-currentpriceprecentage < min_val
                               THEN <member>-currentpriceprecentage ELSE min_val ) ).

      " Sums for % of offer at max discount
      DATA(lv_sum_cost_all) = REDUCE z_a_ret_priceplan_season-stockcostofoffer(
        INIT s = 0
        FOR <member> IN GROUP lv_season_key
        NEXT s = s + <member>-stockcostofoffer ).

      DATA(lv_sum_cost_at_max) = REDUCE z_a_ret_priceplan_season-stockcostofoffer(
        INIT s = 0
        FOR <member> IN GROUP lv_season_key
        NEXT s = COND #( WHEN <member>-currentpriceprecentage = lv_max_disc
                         THEN s + <member>-stockcostofoffer ELSE s ) ).

      " Aggregate summary
      DATA(ls_season_summary) = REDUCE z_a_ret_priceplan_season(
        INIT summary = VALUE z_a_ret_priceplan_season( season = lv_season_key )
        FOR <member> IN GROUP lv_season_key
        NEXT
          " linesonoffer will be assigned from distinct count (see below)
          summary-stockunitsofoffer           = summary-stockunitsofoffer           + <member>-stockunitsofoffer
          summary-stockcostofoffer            = summary-stockcostofoffer            + <member>-stockcostofoffer
          summary-originalretailofofferstock  = summary-originalretailofofferstock  + <member>-originalretailofofferstock
          summary-discretailofofferstock      = summary-discretailofofferstock      + <member>-discretailofofferstock
          summary-averagediscount             = summary-averagediscount             + <member>-averagediscount
          summary-totalstockcost              = summary-totalstockcost              + <member>-totalstockcost
          summary-preofferretailstock         = summary-preofferretailstock         + <member>-preofferretailstock
          summary-newretailstock              = summary-newretailstock              + <member>-newretailstock
          summary-maxdiscount                 = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                                       THEN <member>-currentpriceprecentage ELSE summary-maxdiscount )
          summary-mindiscount                 = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                                       THEN <member>-currentpriceprecentage ELSE summary-mindiscount )
          summary-nooflinesatmaxdiscount      = COND #( WHEN <member>-currentpriceprecentage = lv_max_disc
                                                       THEN summary-nooflinesatmaxdiscount + 1
                                                       ELSE summary-nooflinesatmaxdiscount )
          summary-phase                       = COND #( WHEN summary-phase IS INITIAL
                                                       THEN <member>-phase ELSE summary-phase )
          summary-percentofofferatmaxdis      = COND #( WHEN lv_sum_cost_all > 0
                                                       THEN lv_sum_cost_at_max / lv_sum_cost_all
                                                       ELSE 0 ) ).

      " Distinct material count for this season (linesonoffer)
      DATA(lv_distinct_mat_count) = REDUCE i(
        INIT cnt = 0
        FOR <sm> IN lt_season_mat WHERE ( season = lv_season_key )
        NEXT cnt = cnt + 1 ).
      ls_season_summary-linesonoffer = lv_distinct_mat_count.

      " Compute new stock margin for the aggregated row
      lv_new_num   = ls_season_summary-newretailstock - ls_season_summary-stockcostofoffer.
      lv_new_denom = ls_season_summary-newretailstock.
      ls_season_summary-newstockmargin = COND #( WHEN lv_new_denom > 0 THEN lv_new_num / lv_new_denom ELSE 0 ).

      APPEND ls_season_summary TO lt_result.
    ENDLOOP.

    " --- Total row ------------------------------------------------------------
    DATA(lv_max_value) = REDUCE i(
      INIT max = 0
      FOR <row> IN lt_result_tmp
      NEXT max = COND #( WHEN <row>-currentpriceprecentage > max THEN <row>-currentpriceprecentage ELSE max ) ).

    DATA(lv_min_value) = REDUCE i(
      INIT min = 99999
      FOR <row> IN lt_result_tmp
      NEXT min = COND #( WHEN <row>-currentpriceprecentage < min THEN <row>-currentpriceprecentage ELSE min ) ).

    DATA(lv_max_count) = REDUCE i(
      INIT count = 0
      FOR <row> IN lt_result_tmp WHERE ( currentpriceprecentage = lv_max_value )
      NEXT count = count + 1 ).

    INSERT VALUE #(
      eventid                    = lv_event_id
      season                     = 'Total'
      linesonoffer               = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-linesonoffer )
      stockunitsofoffer          = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-stockunitsofoffer )
      stockcostofoffer           = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-stockcostofoffer )
      originalretailofofferstock = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-originalretailofofferstock )
      discretailofofferstock     = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-discretailofofferstock )
      totalstockcost             = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-totalstockcost )
      preofferretailstock        = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-preofferretailstock )
      newretailstock             = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-newretailstock )
      nooflinesatmaxdiscount     = lv_max_count
      mindiscount                = lv_min_value
      maxdiscount                = lv_max_value
    ) INTO lt_result INDEX 1.

    " Recompute average discount & offer margin for the Total row (index 1)
    READ TABLE lt_result INTO DATA(ls_total) INDEX 1.
    IF sy-subrc = 0 AND ls_total-originalretailofofferstock IS NOT INITIAL.
      ls_total-averagediscount =
        ( ls_total-discretailofofferstock / ls_total-originalretailofofferstock ) - 1.
      ls_total-offermargin =
        ( ls_total-originalretailofofferstock - ls_total-stockcostofoffer )
        / ls_total-originalretailofofferstock.

      " Recalculate new stock margin for total
      DATA(lv_tot_new_num)   = ls_total-newretailstock - ls_total-stockcostofoffer.
      DATA(lv_tot_new_denom) = ls_total-newretailstock.
      ls_total-newstockmargin = COND #( WHEN lv_tot_new_denom > 0 THEN lv_tot_new_num / lv_tot_new_denom ELSE 0 ).

      MODIFY lt_result FROM ls_total INDEX 1.
    ENDIF.

    " --- Prepare final result (payload) ---------------------------------------
    LOOP AT lt_result INTO DATA(ls_out).
      APPEND VALUE #(
        %tky   = keys[ 1 ]-%tky
        %param = VALUE #(
          eventid                    = lv_event_id
          season                     = ls_out-season
          phase                      = ls_out-phase
          linesonoffer               = ls_out-linesonoffer
          stockunitsofoffer          = ls_out-stockunitsofoffer
          stockcostofoffer           = ls_out-stockcostofoffer
          originalretailofofferstock = ls_out-originalretailofofferstock
          discretailofofferstock     = ls_out-discretailofofferstock
          averagediscount            = ls_out-averagediscount
          offermargin                = ls_out-offermargin
          mindiscount                = ls_out-mindiscount
          maxdiscount                = ls_out-maxdiscount
          nooflinesatmaxdiscount     = ls_out-nooflinesatmaxdiscount
          percentofofferatmaxdis     = ls_out-percentofofferatmaxdis
          totalstockcost             = ls_out-stockcostofoffer
          preofferretailstock        = ls_out-originalretailofofferstock
          preofferstockmargin        = ls_out-preofferstockmargin
          newretailstock             = ls_out-newretailstock
          newstockmargin             = ls_out-newstockmargin
          reportingcurrency          = 'AED' ) ) TO result.
    ENDLOOP.

  ENDMETHOD.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  "Depth Report

  METHOD get_depth_data.
    "---------------------------------------------------------------------------
    " Get Depth Level Data (optimized: RANGE-based selects + std tables + bsearch)
    "---------------------------------------------------------------------------

    " --- Declarations ---------------------------------------------------------
    DATA: lt_header       TYPE z_r_ret_priceheader,
          lt_result       TYPE STANDARD TABLE OF z_a_ret_priceplan_depth WITH EMPTY KEY,
          lt_result_tmp   TYPE STANDARD TABLE OF z_a_ret_priceplan_depth WITH EMPTY KEY,
          lt_items        TYPE STANDARD TABLE OF zst_ppd_det_item_sty WITH EMPTY KEY,
          lt_items_tmp    TYPE STANDARD TABLE OF zst_ppd_det_item_sty_cpy WITH EMPTY KEY,
          lv_event_id     TYPE zeventid,
          lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid.

    " Ranges
    DATA: lr_eventids TYPE RANGE OF zeventid,
          lr_mat      TYPE RANGE OF matnr,
          lr_plants   TYPE RANGE OF werks_d,
          lr_generic  TYPE RANGE OF matnr.

    " Prices
    DATA: lt_price         TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY,
          lt_price_var     TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY,
          lt_price_var_tmp TYPE STANDARD TABLE OF z_i_ret_priceplan_stockdata WITH EMPTY KEY.

    " --- Pick event ids from keys --------------------------------------------
    lr_eventids = VALUE #( FOR key IN keys ( sign = 'I' option = 'EQ' low = key-eventid ) ).
    IF lr_eventids IS INITIAL.
      RETURN.
    ENDIF.

    " --- Distinct priceplans for event ids -----------------------------------
    SELECT DISTINCT priceplan, eventid
      FROM z_i_ret_markdownevntitm
      WHERE eventid IN @lr_eventids
        AND priceplan IS NOT INITIAL
      INTO TABLE @DATA(lt_price_plans).

    IF lt_price_plans IS INITIAL.
      RETURN.
    ENDIF.

    " Use the first event id (as in previous methods)
    lv_event_id = lt_price_plans[ 1 ]-eventid.

    " --- Fetch items via FM for each priceplan --------------------------------
    LOOP AT lt_price_plans INTO DATA(ls_evt).
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = ls_evt-priceplan
        TABLES
          et_items        = lt_items.
    ENDLOOP.

    IF lt_items IS INITIAL.
      RETURN.
    ENDIF.

    " --- Working copy & de-dup by material+plant ------------------------------
    lt_items_tmp = CORRESPONDING #( lt_items ).
    SORT lt_items_tmp BY material plant.
    DELETE ADJACENT DUPLICATES FROM lt_items_tmp COMPARING material plant.

    " --- Build RANGE tables: material, plant, generic -------------------------
    DATA lt_mat_sorted     TYPE STANDARD TABLE OF matnr   WITH EMPTY KEY.
    DATA lt_plants_sorted  TYPE STANDARD TABLE OF werks_d WITH EMPTY KEY.
    DATA lt_generic_sorted TYPE STANDARD TABLE OF matnr   WITH EMPTY KEY.

    lt_mat_sorted     = VALUE #( FOR it IN lt_items_tmp ( it-material ) ).
    SORT lt_mat_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_mat_sorted COMPARING ALL FIELDS.

    lt_plants_sorted  = VALUE #( FOR it IN lt_items_tmp ( it-plant ) ).
    SORT lt_plants_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_plants_sorted COMPARING ALL FIELDS.

    " If your FM already sets product_category in lt_items_tmp, this works; else it will be empty and the variant branch won't trigger
    lt_generic_sorted = VALUE #( FOR it IN lt_items_tmp WHERE ( product_category = '01' ) ( it-material ) ).
    SORT lt_generic_sorted.
    DELETE ADJACENT DUPLICATES FROM lt_generic_sorted COMPARING ALL FIELDS.

    lr_mat     = VALUE #( FOR m IN lt_mat_sorted     ( sign = 'I' option = 'EQ' low = m ) ).
    lr_plants  = VALUE #( FOR p IN lt_plants_sorted  ( sign = 'I' option = 'EQ' low = p ) ).
    lr_generic = VALUE #( FOR g IN lt_generic_sorted ( sign = 'I' option = 'EQ' low = g ) ).

    " --- Product master: normal items -----------------------------------------
    SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      WHERE product IN @lr_mat
      INTO TABLE @DATA(lt_product).
    SORT lt_product BY product.

    " --- Product master for variants: generic-to-plant mapping -----------------
    SELECT p~product,
           p~productcategory,
           p~crossplantconfigurableproduct,
           ppd~plant
      FROM i_product AS p
      INNER JOIN z_a_ret_priceplan_plantdata AS ppd
        ON ppd~product = p~product
      WHERE p~crossplantconfigurableproduct IN @lr_generic
        AND ppd~plant IN @lr_plants
      INTO TABLE @DATA(lt_product_var_map).
    SORT lt_product_var_map BY product plant.

    " --- Prices: normal items (matnr + plant) ---------------------------------
    SELECT *
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr          IN @lr_mat
        AND valuation_area IN @lr_plants
      INTO TABLE @lt_price.
    SORT lt_price BY matnr valuation_area productcategory.

    " --- Prices: variant items (product + plant) -------------------------------
    DATA lt_var_products TYPE STANDARD TABLE OF matnr WITH EMPTY KEY.
    lt_var_products = VALUE #( FOR v IN lt_product_var_map ( v-product ) ).
    DATA lr_var_products TYPE RANGE OF matnr.
    lr_var_products = VALUE #( FOR vp IN lt_var_products ( sign = 'I' option = 'EQ' low = vp ) ).

    SELECT *
      FROM z_i_ret_priceplan_stockdata
      WHERE matnr          IN @lr_var_products
        AND valuation_area IN @lr_plants
      INTO TABLE @lt_price_var.

    " --- Aggregate variant price data by Generic + Plant ----------------------
    SORT lt_price_var BY crossplantconfigurableproduct valuation_area.
    CLEAR lt_price_var_tmp.

    LOOP AT lt_price_var INTO DATA(ls_var)
      GROUP BY ( key_generic = ls_var-crossplantconfigurableproduct
                 key_valarea = ls_var-valuation_area ) INTO DATA(lv_var_key).

      DATA(ls_agg_var) = VALUE z_i_ret_priceplan_stockdata(
        crossplantconfigurableproduct = lv_var_key-key_generic
        valuation_area                = lv_var_key-key_valarea ).

      LOOP AT GROUP lv_var_key INTO DATA(ls_var_member).
        ls_agg_var-salk3                    += ls_var_member-salk3.
        ls_agg_var-lbkum                    += ls_var_member-lbkum.
        ls_agg_var-moving_price             += ls_var_member-moving_price.
        ls_agg_var-standard_price           += ls_var_member-standard_price.
        ls_agg_var-price_control_indicator   = COND #(
          WHEN ls_agg_var-price_control_indicator IS INITIAL
          THEN ls_var_member-price_control_indicator
          ELSE ls_agg_var-price_control_indicator ).
        ls_agg_var-currency                 = ls_var_member-currency.
        ls_agg_var-productcategory          = ls_var_member-productcategory.
        ls_agg_var-site                     = ls_var_member-site.
        ls_agg_var-baseunit                 = ls_var_member-baseunit.
        ls_agg_var-bwtar                    = ls_var_member-bwtar.
        ls_agg_var-lvorm                    = ls_var_member-lvorm.
      ENDLOOP.

      APPEND ls_agg_var TO lt_price_var_tmp.
    ENDLOOP.

    " Merge aggregated variants into the price table
    APPEND LINES OF lt_price_var_tmp TO lt_price.
    SORT lt_price BY matnr valuation_area productcategory crossplantconfigurableproduct.

    " --- Assign product category via product master ---------------------------
    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<fs_item>).
      READ TABLE lt_product INTO DATA(ls_prod)
           WITH KEY product = <fs_item>-material
           BINARY SEARCH.
      IF sy-subrc = 0.
        <fs_item>-product_category = ls_prod-productcategory.
      ENDIF.
    ENDLOOP.
    UNASSIGN <fs_item>.

    " --- Compute line-level prices & metrics ----------------------------------
    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<fs_item1>).

      DATA lv_price  TYPE stprs VALUE 0.
      DATA lv_price1 TYPE stprs VALUE 0.
      DATA: lv_perc_change_curr_price TYPE p.

      " Normal items (category '00'): lookup matnr + plant
      IF <fs_item1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price)
             WITH KEY matnr          = <fs_item1>-material
                      valuation_area = <fs_item1>-plant
                      productcategory = '00'
             BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            lv_price = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ELSEIF ls_price-lbkum > 0 AND ls_price-salk3 IS NOT INITIAL.
            lv_price = ls_price-salk3 / ls_price-lbkum.
          ELSE.
            lv_price = 0.
          ENDIF.
        ENDIF.
      ENDIF.

      " Variant items (category '01'): lookup generic + plant (productcategory '02')
      IF <fs_item1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1)
             WITH KEY crossplantconfigurableproduct = <fs_item1>-material
                      valuation_area                = <fs_item1>-plant
                      productcategory               = '02'
             BINARY SEARCH.
        IF sy-subrc = 0.
          IF ls_price1-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            lv_price1 = ls_price1-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price1 = ls_price1-moving_price.
          ELSEIF ls_price1-lbkum > 0 AND ls_price1-salk3 IS NOT INITIAL.
            lv_price1 = ls_price1-salk3 / ls_price1-lbkum.
          ELSE.
            lv_price1 = 0.
          ENDIF.
          " If variant stock cost should be total salk3 instead of unit price, use:
          " lv_price1 = ls_price1-salk3.
        ENDIF.
      ENDIF.

      " Remove leading zeros if needed
      lv_priceplan_id = lv_event_id.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      " Add a working row
      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<fs_res_tmp>).
      IF <fs_res_tmp> IS ASSIGNED.
        <fs_res_tmp>-eventid = lv_priceplan_id.

        " Depth bucket mapping (from current % change)
        lv_perc_change_curr_price = abs( <fs_item1>-perc_change_curr_price ).

        IF     lv_perc_change_curr_price BETWEEN 0  AND 10.
          <fs_res_tmp>-depth = '0-10'.
        ELSEIF lv_perc_change_curr_price BETWEEN 11 AND 20.
          <fs_res_tmp>-depth = '10-20'.
        ELSEIF lv_perc_change_curr_price BETWEEN 21 AND 30.
          <fs_res_tmp>-depth = '20-30'.
        ELSEIF lv_perc_change_curr_price BETWEEN 31 AND 40.
          <fs_res_tmp>-depth = '30-40'.
        ELSEIF lv_perc_change_curr_price BETWEEN 41 AND 50.
          <fs_res_tmp>-depth = '40-50'.
        ELSEIF lv_perc_change_curr_price BETWEEN 51 AND 60.
          <fs_res_tmp>-depth = '50-60'.
        ELSEIF lv_perc_change_curr_price BETWEEN 61 AND 70.
          <fs_res_tmp>-depth = '60-70'.
        ELSEIF lv_perc_change_curr_price BETWEEN 71 AND 80.
          <fs_res_tmp>-depth = '70-80'.
        ELSEIF lv_perc_change_curr_price BETWEEN 81 AND 90.
          <fs_res_tmp>-depth = '80-90'.
        ELSEIF lv_perc_change_curr_price BETWEEN 91 AND 100.
          <fs_res_tmp>-depth = '90-100'.
        ENDIF.

        " Per-line metrics
        <fs_res_tmp>-linesonoffer      = 1.
        <fs_res_tmp>-stockunitsofoffer = <fs_item1>-stock.

        IF <fs_res_tmp>-stockunitsofoffer IS NOT INITIAL.
          IF <fs_item1>-product_category = '00'.
            <fs_res_tmp>-stockcostofoffer = <fs_item1>-stock * lv_price.
          ELSE. " '01' variant
            <fs_res_tmp>-stockcostofoffer = <fs_item1>-stock * lv_price1.
          ENDIF.
        ENDIF.

        <fs_res_tmp>-originalretailofofferstock = <fs_item1>-final_price.
        <fs_res_tmp>-discretailofofferstock     = <fs_item1>-current_sales_price.

        IF <fs_res_tmp>-originalretailofofferstock IS NOT INITIAL.
          <fs_res_tmp>-averagediscount =
            ( <fs_res_tmp>-discretailofofferstock / <fs_res_tmp>-originalretailofofferstock ) - 1.
          <fs_res_tmp>-offermargin =
            ( <fs_res_tmp>-originalretailofofferstock - <fs_res_tmp>-stockcostofoffer )
            / <fs_res_tmp>-originalretailofofferstock.
        ENDIF.

        <fs_res_tmp>-mindiscount = <fs_item1>-perc_change_curr_price.
        <fs_res_tmp>-maxdiscount = <fs_item1>-perc_change_curr_price.

        " Totals align to stock cost fields in final mapping
        <fs_res_tmp>-totalstockcost      = <fs_res_tmp>-stockcostofoffer.
        <fs_res_tmp>-preofferretailstock = <fs_res_tmp>-originalretailofofferstock.

        " New retail stock and margin
        DATA(lv_new_retail) = <fs_res_tmp>-originalretailofofferstock
                              - ( <fs_res_tmp>-originalretailofofferstock - <fs_res_tmp>-discretailofofferstock ).
        <fs_res_tmp>-newretailstock = lv_new_retail.

        DATA(lv_new_num)   = lv_new_retail - <fs_res_tmp>-stockcostofoffer.
        DATA(lv_new_denom) = lv_new_retail.
        <fs_res_tmp>-newstockmargin = COND #( WHEN lv_new_denom > 0 THEN lv_new_num / lv_new_denom ELSE 0 ).

        " Additional percentages
        <fs_res_tmp>-currentpriceprecentage = <fs_item1>-perc_change_curr_price.
        <fs_res_tmp>-initialpriceprecentage = <fs_item1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <fs_item1>, <fs_res_tmp>.

    " =======================================================================
    " Distinct material count per depth (only actual items are counted)
    " Build (depth, material) pairs by reusing the depth bucketing over lt_items_tmp
    " =======================================================================
    TYPES: BEGIN OF ty_depth_mat,
             depth    TYPE z_a_ret_priceplan_depth-depth,
             material TYPE matnr,
           END OF ty_depth_mat.
    DATA lt_depth_mat TYPE STANDARD TABLE OF ty_depth_mat WITH EMPTY KEY.
    DATA lv_depth TYPE z_a_ret_priceplan_depth-depth.

    LOOP AT lt_items_tmp INTO DATA(ls_itm).
      lv_perc_change_curr_price = abs( ls_itm-perc_change_curr_price ).

      IF     lv_perc_change_curr_price BETWEEN 0  AND 10.
        lv_depth = '0-10'.
      ELSEIF lv_perc_change_curr_price BETWEEN 11 AND 20.
        lv_depth = '10-20'.
      ELSEIF lv_perc_change_curr_price BETWEEN 21 AND 30.
        lv_depth = '20-30'.
      ELSEIF lv_perc_change_curr_price BETWEEN 31 AND 40.
        lv_depth = '30-40'.
      ELSEIF lv_perc_change_curr_price BETWEEN 41 AND 50.
        lv_depth = '40-50'.
      ELSEIF lv_perc_change_curr_price BETWEEN 51 AND 60.
        lv_depth = '50-60'.
      ELSEIF lv_perc_change_curr_price BETWEEN 61 AND 70.
        lv_depth = '60-70'.
      ELSEIF lv_perc_change_curr_price BETWEEN 71 AND 80.
        lv_depth = '70-80'.
      ELSEIF lv_perc_change_curr_price BETWEEN 81 AND 90.
        lv_depth = '80-90'.
      ELSEIF lv_perc_change_curr_price BETWEEN 91 AND 100.
        lv_depth = '90-100'.
      ENDIF.

      IF lv_depth IS NOT INITIAL.
        APPEND VALUE ty_depth_mat( depth = lv_depth material = ls_itm-material ) TO lt_depth_mat.
      ENDIF.
    ENDLOOP.

    " De-dup (depth, material)
    SORT lt_depth_mat BY depth material.
    DELETE ADJACENT DUPLICATES FROM lt_depth_mat COMPARING depth material.

    " --- Aggregate data by depth ---------------------------------------------
    LOOP AT lt_result_tmp INTO DATA(ls_data)
      GROUP BY ls_data-depth INTO DATA(lv_depth_key).

      " Max & min discount in this depth group
      DATA(lv_max_disc) = REDUCE z_a_ret_priceplan_depth-currentpriceprecentage(
        INIT max_val = CONV z_a_ret_priceplan_depth-currentpriceprecentage( 0 )
        FOR <member> IN GROUP lv_depth_key
        NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                               THEN <member>-currentpriceprecentage ELSE max_val ) ).

      DATA(lv_min_disc) = REDUCE z_a_ret_priceplan_depth-currentpriceprecentage(
        INIT min_val = CONV z_a_ret_priceplan_depth-currentpriceprecentage( 99999 )
        FOR <member> IN GROUP lv_depth_key
        NEXT min_val = COND #( WHEN <member>-currentpriceprecentage < min_val
                               THEN <member>-currentpriceprecentage ELSE min_val ) ).

      " Sums for % of offer at max discount
      DATA(lv_sum_cost_all) = REDUCE z_a_ret_priceplan_depth-stockcostofoffer(
        INIT s = 0
        FOR <member> IN GROUP lv_depth_key
        NEXT s = s + <member>-stockcostofoffer ).

      DATA(lv_sum_cost_at_max) = REDUCE z_a_ret_priceplan_depth-stockcostofoffer(
        INIT s = 0
        FOR <member> IN GROUP lv_depth_key
        NEXT s = COND #( WHEN <member>-currentpriceprecentage = lv_max_disc
                         THEN s + <member>-stockcostofoffer ELSE s ) ).

      " Aggregate summary (do NOT increment linesonoffer here)
      DATA(ls_depth_summary) = REDUCE z_a_ret_priceplan_depth(
        INIT summary = VALUE z_a_ret_priceplan_depth( depth = lv_depth_key )
        FOR <member> IN GROUP lv_depth_key
        NEXT
          summary-stockunitsofoffer           = summary-stockunitsofoffer           + <member>-stockunitsofoffer
          summary-stockcostofoffer            = summary-stockcostofoffer            + <member>-stockcostofoffer
          summary-originalretailofofferstock  = summary-originalretailofofferstock  + <member>-originalretailofofferstock
          summary-discretailofofferstock      = summary-discretailofofferstock      + <member>-discretailofofferstock
          summary-averagediscount             = summary-averagediscount             + <member>-averagediscount
          summary-totalstockcost              = summary-totalstockcost              + <member>-totalstockcost
          summary-preofferretailstock         = summary-preofferretailstock         + <member>-preofferretailstock
          summary-newretailstock              = summary-newretailstock              + <member>-newretailstock
          summary-maxdiscount                 = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                                       THEN <member>-currentpriceprecentage ELSE summary-maxdiscount )
          summary-mindiscount                 = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                                       THEN <member>-currentpriceprecentage ELSE summary-mindiscount )
          summary-nooflinesatmaxdiscount      = COND #( WHEN <member>-currentpriceprecentage = lv_max_disc
                                                       THEN summary-nooflinesatmaxdiscount + 1
                                                       ELSE summary-nooflinesatmaxdiscount )
          summary-percentofofferatmaxdis      = COND #( WHEN lv_sum_cost_all > 0
                                                       THEN lv_sum_cost_at_max / lv_sum_cost_all
                                                       ELSE 0 ) ).

      " Distinct material count for this depth bucket
      DATA(lv_distinct_mat_count) = REDUCE i(
        INIT cnt = 0
        FOR <dm> IN lt_depth_mat WHERE ( depth = lv_depth_key )
        NEXT cnt = cnt + 1 ).
      ls_depth_summary-linesonoffer = lv_distinct_mat_count.

      " Compute new stock margin for the aggregated row
      lv_new_num   = ls_depth_summary-newretailstock - ls_depth_summary-stockcostofoffer.
      lv_new_denom = ls_depth_summary-newretailstock.
      ls_depth_summary-newstockmargin = COND #( WHEN lv_new_denom > 0 THEN lv_new_num / lv_new_denom ELSE 0 ).

      APPEND ls_depth_summary TO lt_result.
    ENDLOOP.

    " --- Total row ------------------------------------------------------------
    DATA(lv_max_value) = REDUCE i(
      INIT max = 0
      FOR <row> IN lt_result_tmp
      NEXT max = COND #( WHEN <row>-currentpriceprecentage > max THEN <row>-currentpriceprecentage ELSE max ) ).

    DATA(lv_min_value) = REDUCE i(
      INIT min = 99999
      FOR <row> IN lt_result_tmp
      NEXT min = COND #( WHEN <row>-currentpriceprecentage < min THEN <row>-currentpriceprecentage ELSE min ) ).

    DATA(lv_max_count) = REDUCE i(
      INIT count = 0
      FOR <row> IN lt_result_tmp WHERE ( currentpriceprecentage = lv_max_value )
      NEXT count = count + 1 ).

    INSERT VALUE #(
      eventid                    = lv_event_id
      depth                      = 'Total'
      linesonoffer               = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-linesonoffer )
      stockunitsofoffer          = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-stockunitsofoffer )
      stockcostofoffer           = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-stockcostofoffer )
      originalretailofofferstock = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-originalretailofofferstock )
      discretailofofferstock     = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-discretailofofferstock )
      totalstockcost             = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-totalstockcost )
      preofferretailstock        = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-preofferretailstock )
      newretailstock             = REDUCE i( INIT s = 0 FOR <r> IN lt_result NEXT s = s + <r>-newretailstock )
      nooflinesatmaxdiscount     = lv_max_count
      mindiscount                = lv_min_value
      maxdiscount                = lv_max_value
    ) INTO lt_result INDEX 1.

    " Recompute average discount & offer margin for the Total row (index 1)
    READ TABLE lt_result INTO DATA(ls_total) INDEX 1.
    IF sy-subrc = 0 AND ls_total-originalretailofofferstock IS NOT INITIAL.
      ls_total-averagediscount =
        ( ls_total-discretailofofferstock / ls_total-originalretailofofferstock ) - 1.
      ls_total-offermargin =
        ( ls_total-originalretailofofferstock - ls_total-stockcostofoffer )
        / ls_total-originalretailofofferstock.

      " Recalculate new stock margin for total
      DATA(lv_tot_new_num)   = ls_total-newretailstock - ls_total-stockcostofoffer.
      DATA(lv_tot_new_denom) = ls_total-newretailstock.
      ls_total-newstockmargin = COND #( WHEN lv_tot_new_denom > 0 THEN lv_tot_new_num / lv_tot_new_denom ELSE 0 ).

      MODIFY lt_result FROM ls_total INDEX 1.
    ENDIF.

    " --- Prepare final result (payload) ---------------------------------------
    LOOP AT lt_result INTO DATA(ls_out).
      APPEND VALUE #(
        %tky   = keys[ 1 ]-%tky
        %param = VALUE #(
          eventid                    = lv_event_id
          depth                      = ls_out-depth
          linesonoffer               = ls_out-linesonoffer
          stockunitsofoffer          = ls_out-stockunitsofoffer
          stockcostofoffer           = ls_out-stockcostofoffer
          originalretailofofferstock = ls_out-originalretailofofferstock
          discretailofofferstock     = ls_out-discretailofofferstock
          averagediscount            = ls_out-averagediscount
          offermargin                = ls_out-offermargin
          mindiscount                = ls_out-mindiscount
          maxdiscount                = ls_out-maxdiscount
          nooflinesatmaxdiscount     = ls_out-nooflinesatmaxdiscount
          percentofofferatmaxdis     = ls_out-percentofofferatmaxdis
          totalstockcost             = ls_out-stockcostofoffer
          preofferretailstock        = ls_out-originalretailofofferstock
          preofferstockmargin        = ls_out-preofferstockmargin
          newretailstock             = ls_out-newretailstock
          newstockmargin             = ls_out-newstockmargin
          reportingcurrency          = 'AED' ) ) TO result.
    ENDLOOP.

  ENDMETHOD.


ENDCLASS.

CLASS lsc_z_r_ret_promo_markdown_sum DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ret_promo_markdown_sum IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
