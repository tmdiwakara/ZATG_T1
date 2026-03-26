CLASS lhc_z_r_ret_priceheader DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR price_plan RESULT result.

    METHODS get_brand_data FOR READ
      IMPORTING keys FOR FUNCTION price_plan~get_brand_data RESULT result.
    METHODS get_season_data FOR READ
      IMPORTING keys FOR FUNCTION price_plan~get_season_data RESULT result.
    METHODS get_depth_data FOR READ
      IMPORTING keys FOR FUNCTION price_plan~get_depth_data RESULT result.
    METHODS get_consoli_data FOR READ
      IMPORTING keys FOR FUNCTION price_plan~get_consoli_data RESULT result.

ENDCLASS.

CLASS lhc_z_r_ret_priceheader IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_brand_data."-------------------------------------------------------------------------------------------Get Brand Level Data

    DATA: lt_header     TYPE z_r_ret_priceheader,
          lt_result     TYPE STANDARD TABLE OF z_a_ret_priceplan_brand,
          lt_result_tmp TYPE STANDARD TABLE OF z_a_ret_priceplan_brand,
          lt_items      TYPE TABLE OF zst_ppd_det_item_sty,
          lt_items_tmp  TYPE TABLE OF zst_ppd_det_item_sty_cpy.

    DATA: lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid.

    TYPES: lty_price_varient TYPE z_i_ret_priceplan_stockdata.

    "Pick priceplan id from keys
    lv_priceplan_id = keys[ 1 ]-%tky.

    IF lv_priceplan_id IS NOT INITIAL.
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = lv_priceplan_id
        TABLES
          et_items        = lt_items.
    ENDIF.

    IF lt_items IS NOT INITIAL.
      lt_items_tmp = CORRESPONDING #( lt_items ).

      "Get product brand
      SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE product = @lt_items_tmp-material
      INTO TABLE @DATA(lt_product).

*      SELECT i_product~product, brand, ProductCategory, plant
*      FROM i_product
*      INNER JOIN z_a_ret_priceplan_plantdata ON z_a_ret_priceplan_plantdata~Product = i_product~Product
*      FOR ALL ENTRIES IN @lt_product
*      WHERE CrossPlantConfigurableProduct = @lt_product-product
*      INTO TABLE @DATA(lt_product_varient).

      SELECT i_product~product, brand, productcategory, plant
      FROM i_product
      INNER JOIN z_a_ret_priceplan_plantdata ON z_a_ret_priceplan_plantdata~product = i_product~product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE crossplantconfigurableproduct = @lt_items_tmp-material
            AND plant = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_product_varientcpy).

      "Get brand text
      SELECT brand, brandname
      FROM i_brandtext
      FOR ALL ENTRIES IN @lt_product
      WHERE brand = @lt_product-brand
      INTO TABLE @DATA(lt_brand).

      "get item price
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE matnr = @lt_items_tmp-material AND
            valuation_area = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_price).

      "get item price varient
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_product_varientcpy
      WHERE matnr = @lt_product_varientcpy-product
      AND valuation_area = @lt_product_varientcpy-plant
      INTO TABLE @DATA(lt_price_varient).

*      LOOP AT lt_items_tmp INTO DATA(ls_item_tmp).
*        READ TABLE lt_product_varient INTO DATA(ls_product_varient) WITH KEY product = ls_item_tmp-material.
*        IF sy-subrc = 0.
*          READ TABLE lt_price_varient INTO DATA(ls_price_varient) WITH KEY matnr = ls_product_varient-product
*                                                                      valuation_area = ls_item_tmp-plant.
*          IF sy-subrc = 0.
*            ls_item_tmp-final_price = ls_price_varient-standard_price * ls_item_tmp-stock.
*            MODIFY TABLE lt_items_tmp FROM ls_item_tmp.
*          ENDIF.
*        ENDIF.
*      ENDLOOP.

      SORT lt_price_varient BY valuation_area.
      DATA(lt_price_varienttmp) = lt_price_varient.
      CLEAR lt_price_varienttmp.

      " Sum up price varient data based on CrossPlantConfigurableProduct(Genaric Material)
      LOOP AT lt_price_varient INTO DATA(ls_material)
           GROUP BY ls_material-crossplantconfigurableproduct
           INTO DATA(lv_group_key).

        " Using VALUE constructor with inline data declarations
        DATA(ls_aggregated) = VALUE lty_price_varient(
          crossplantconfigurableproduct = lv_group_key
        ).

        " Modern syntax: LOOP AT GROUP to sum values
        LOOP AT GROUP lv_group_key INTO DATA(ls_group_member).
          ls_aggregated-salk3 += ls_group_member-salk3.
          ls_aggregated-lbkum += ls_group_member-lbkum.
          ls_aggregated-moving_price += ls_group_member-moving_price.
          ls_aggregated-standard_price += ls_group_member-standard_price.

          ls_aggregated-crossplantconfigurableproduct = ls_group_member-crossplantconfigurableproduct.
*          ls_aggregated-Matnr = ls_group_member-Matnr.
          ls_aggregated-valuation_area = ls_group_member-valuation_area.
          ls_aggregated-bwtar = ls_group_member-bwtar.
          ls_aggregated-lvorm = ls_group_member-lvorm.
          ls_aggregated-baseunit = ls_group_member-baseunit.
          ls_aggregated-site = ls_group_member-site.
          ls_aggregated-currency = ls_group_member-currency.
          ls_aggregated-price_control_indicator = ls_group_member-price_control_indicator.
          ls_aggregated-productcategory = ls_group_member-productcategory.
        ENDLOOP.

        " Append to result table
        APPEND ls_aggregated TO lt_price_varienttmp.
      ENDLOOP.

      "Copy aggregated varient price data to price table
      APPEND LINES OF lt_price_varienttmp TO lt_price.

      "Assign brand and brand text to items
      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
        READ TABLE lt_product INTO DATA(ls_product) WITH KEY product = <lf_item_tmp>-material.
        IF sy-subrc = 0.
          <lf_item_tmp>-brand = ls_product-brand.
          <lf_item_tmp>-product_category = ls_product-productcategory.
        ENDIF.
        READ TABLE lt_brand INTO DATA(ls_brand) WITH KEY brand = <lf_item_tmp>-brand.
        IF sy-subrc = 0.
          <lf_item_tmp>-brand_txt = ls_brand-brandname.
        ENDIF.
      ENDLOOP.
      UNASSIGN: <lf_item_tmp>.
    ENDIF.

    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp1>).

      IF <lf_item_tmp1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material productcategory = '00'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            DATA(lv_price) = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ENDIF.
        ENDIF.
      ENDIF.

      IF <lf_item_tmp1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1) WITH KEY crossplantconfigurableproduct = <lf_item_tmp1>-material productcategory = '02'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            DATA(lv_price1) = ls_price-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price = ls_price1-moving_price.
          ENDIF.

          lv_price = ls_price1-salk3.
        ENDIF.
      ENDIF.

      "Remove leading zeros
*      lv_priceplan_id = |{  lv_priceplan_id ALPHA = OUT } |.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<lf_result_tmp>).
      IF <lf_result_tmp> IS ASSIGNED.
        <lf_result_tmp>-eventid = lv_priceplan_id.
        <lf_result_tmp>-brand = <lf_item_tmp1>-brand_txt.
        <lf_result_tmp>-linesonoffer = ''.
        <lf_result_tmp>-stockunitsofoffer = <lf_item_tmp1>-stock.

        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = lv_price.
          ENDIF.
        ENDIF.

*        <lf_result_tmp>-OriginalRetailofOfferStock = <lf_item_tmp1>-stock * lv_price.
        <lf_result_tmp>-originalretailofofferstock = <lf_item_tmp1>-final_price.
        <lf_result_tmp>-discretailofofferstock = <lf_item_tmp1>-current_sales_price.
        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-averagediscount = ( <lf_result_tmp>-discretailofofferstock / <lf_result_tmp>-originalretailofofferstock ) - 1.
        ENDIF.
        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-offermargin = ( <lf_result_tmp>-originalretailofofferstock - <lf_result_tmp>-stockcostofoffer ) / <lf_result_tmp>-originalretailofofferstock.
        ENDIF..
        <lf_result_tmp>-mindiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-maxdiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-nooflinesatmaxdiscount = ''.
        <lf_result_tmp>-percentofofferatmaxdis = ''.

*        <lf_result_tmp>-TotalStockCost = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = lv_price.
          ENDIF.
        ENDIF.

        <lf_result_tmp>-preofferretailstock = ''.
        <lf_result_tmp>-preofferstockmargin = ''.
        <lf_result_tmp>-newretailstock = ''.
        <lf_result_tmp>-newstockmargin = ''.

*        Populate other fields as needed
        <lf_result_tmp>-currentpriceprecentage = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-initialpriceprecentage = <lf_item_tmp1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <lf_item_tmp1>, <lf_result_tmp>."

    "Aggregate data by brand
    LOOP AT lt_result_tmp INTO DATA(ls_data)
    GROUP BY ls_data-brand INTO DATA(lv_brand_key).

      " First pass: Find the maximum stock unit for this brand group
      DATA(lv_max_stock) = REDUCE z_a_ret_priceplan_brand-currentpriceprecentage(
                                    INIT max_val = CONV z_a_ret_priceplan_brand-currentpriceprecentage( 0 )
                                    FOR <member> IN GROUP lv_brand_key
                                    NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                                                          THEN <member>-currentpriceprecentage
                                                          ELSE max_val ) ).

      " Calculate sum of stock cost for items at max discount
      DATA(lv_stock_cost_at_max) = REDUCE z_a_ret_priceplan_season-stockcostofoffer(
                                    INIT sum_cost = 0
                                    FOR <member> IN GROUP lv_brand_key
                                    NEXT sum_cost = COND #( WHEN <member>-currentpriceprecentage = lv_max_stock
                                                           THEN sum_cost + <member>-stockcostofoffer
                                                           ELSE sum_cost ) ).

      " Sum all records for this brand using REDUCE
      DATA(ls_brand_summary) = REDUCE z_a_ret_priceplan_brand(
        INIT summary = VALUE z_a_ret_priceplan_brand( brand = lv_brand_key )
        FOR <member> IN GROUP lv_brand_key
        NEXT summary-linesonoffer = summary-linesonoffer + 1
             summary-stockunitsofoffer = summary-stockunitsofoffer + <member>-stockunitsofoffer
             summary-stockcostofoffer = summary-stockcostofoffer + <member>-stockcostofoffer
             summary-originalretailofofferstock = summary-originalretailofofferstock + <member>-originalretailofofferstock
             summary-discretailofofferstock = summary-discretailofofferstock + <member>-discretailofofferstock
             summary-averagediscount = summary-averagediscount + <member>-averagediscount
*             summary-AverageDiscount = COND #( WHEN summary-AverageDiscount IS INITIAL
*                                               THEN <member>-AverageDiscount
*                                               ELSE ( ( summary-AverageDiscount * ( summary-LinesOnOffer - 1 ) ) + <member>-AverageDiscount ) / summary-LinesOnOffer )
             summary-totalstockcost = summary-totalstockcost + <member>-totalstockcost
             summary-preofferretailstock = summary-preofferretailstock + <member>-preofferretailstock
             summary-newretailstock = summary-newretailstock + <member>-newretailstock

             summary-maxdiscount = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-maxdiscount )
             summary-mindiscount = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-mindiscount )
             summary-nooflinesatmaxdiscount = COND #( WHEN <member>-currentpriceprecentage = lv_max_stock
                                                      THEN summary-nooflinesatmaxdiscount + 1
                                                      ELSE summary-nooflinesatmaxdiscount )

             " (Sum of Stock Cost for items at max % discount / Sum of Stock Cost for all items)
             summary-percentofofferatmaxdis = COND #( WHEN <member>-stockcostofoffer > 0
                                                        THEN ( lv_stock_cost_at_max / <member>-stockcostofoffer )
                                                        ELSE 0 )

).
      APPEND ls_brand_summary TO lt_result.
    ENDLOOP.

    " Find maximum value first
    DATA(lv_max_value) = REDUCE i( INIT max = 0
                                  FOR <row> IN lt_result_tmp
                                  NEXT max = COND #( WHEN <row>-currentpriceprecentage > max
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE max ) ).

    " Find minimum value first
    DATA(lv_min_value) = REDUCE i( INIT min = 99999
                                  FOR <row> IN lt_result_tmp
                                  NEXT min = COND #( WHEN <row>-currentpriceprecentage < min
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE min ) ).

    " Count occurrences of maximum value
    DATA(lv_max_count) = REDUCE i( INIT count = 0
                                  FOR <row> IN lt_result_tmp
                                  WHERE ( currentpriceprecentage = lv_max_value )
                                  NEXT count = count + 1 ).

    "Calculate total row
    INSERT VALUE #(
        eventid = lv_priceplan_id
        brand = 'Total'
        linesonoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-linesonoffer )
        stockunitsofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockunitsofoffer )
        stockcostofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockcostofoffer )
        originalretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-originalretailofofferstock )
        discretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-discretailofofferstock )
        totalstockcost = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-totalstockcost )
        preofferretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-preofferretailstock )
        newretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-newretailstock )
        nooflinesatmaxdiscount = lv_max_count
        mindiscount = lv_min_value
        maxdiscount = lv_max_value
    ) INTO lt_result INDEX 1.


    "Prepare final result
    LOOP AT lt_result INTO DATA(ls_result_tmp).
      IF sy-tabix = 1 AND ls_result_tmp-originalretailofofferstock IS NOT INITIAL.
        ls_result_tmp-averagediscount = ( ls_result_tmp-discretailofofferstock / ls_result_tmp-originalretailofofferstock ) - 1.
        ls_result_tmp-offermargin = ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-stockcostofoffer ) / ls_result_tmp-originalretailofofferstock.
      ENDIF.

      DATA(lv_newstock) = ( ls_result_tmp-newretailstock - ls_result_tmp-stockcostofoffer ).
      DATA(lv_newstock1) = ( ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) ).
      IF lv_newstock1 IS NOT INITIAL.
        ls_result_tmp-newstockmargin = lv_newstock / lv_newstock1.
      ELSE.
        ls_result_tmp-newstockmargin = 0.
      ENDIF.

      APPEND VALUE #( %tky = keys[ 1 ]-%tky
                       %param = VALUE #( eventid = lv_priceplan_id
                                         brand = ls_result_tmp-brand
                                         linesonoffer = ls_result_tmp-linesonoffer
                                         stockunitsofoffer = ls_result_tmp-stockunitsofoffer
                                         stockcostofoffer = ls_result_tmp-stockcostofoffer
                                         originalretailofofferstock = ls_result_tmp-originalretailofofferstock
                                         discretailofofferstock = ls_result_tmp-discretailofofferstock
                                         averagediscount = ls_result_tmp-averagediscount
                                         offermargin = ls_result_tmp-offermargin
                                         mindiscount = ls_result_tmp-mindiscount
                                         maxdiscount = ls_result_tmp-maxdiscount
                                         nooflinesatmaxdiscount = ls_result_tmp-nooflinesatmaxdiscount
                                         percentofofferatmaxdis = ls_result_tmp-percentofofferatmaxdis
                                         totalstockcost = ls_result_tmp-stockcostofoffer
                                         preofferretailstock = ls_result_tmp-originalretailofofferstock
                                         preofferstockmargin = ls_result_tmp-preofferstockmargin
                                         newretailstock = ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) "ls_result_tmp-NewRetailStock
                                         newstockmargin = ls_result_tmp-newstockmargin
*                                         NewStockMargin = ( ls_result_tmp-NewRetailStock - ls_result_tmp-StockCostofOffer ) /
*                                         ( ls_result_tmp-OriginalRetailofOfferStock - ( ls_result_tmp-OriginalRetailofOfferStock - ls_result_tmp-DiscRetailofOfferStock ) )
                                      ) ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_season_data."-------------------------------------------------------------------------------------------Get Season Level Data

    DATA: lt_header     TYPE z_r_ret_priceheader,
          lt_result     TYPE STANDARD TABLE OF z_a_ret_priceplan_season,
          lt_result_tmp TYPE STANDARD TABLE OF z_a_ret_priceplan_season,
          lt_items      TYPE TABLE OF zst_ppd_det_item_sty,
          lt_items_tmp  TYPE TABLE OF zst_ppd_det_item_sty_cpy.

    DATA: lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid.

    TYPES: lty_price_varient TYPE z_i_ret_priceplan_stockdata.

    "Pick priceplan id from keys
    lv_priceplan_id = keys[ 1 ]-%tky.

    IF lv_priceplan_id IS NOT INITIAL.
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = lv_priceplan_id
        TABLES
          et_items        = lt_items.
    ENDIF.

    IF lt_items IS NOT INITIAL.
      lt_items_tmp = CORRESPONDING #( lt_items ).

      "Get product brand
      SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE product = @lt_items_tmp-material
      INTO TABLE @DATA(lt_product).

      SELECT i_product~product, brand, productcategory, plant
      FROM i_product
      INNER JOIN z_a_ret_priceplan_plantdata ON z_a_ret_priceplan_plantdata~product = i_product~product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE crossplantconfigurableproduct = @lt_items_tmp-material
            AND plant = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_product_varientcpy).
*
*      "Get brand text
*      SELECT Brand, brandname
*      FROM I_BrandText
*      FOR ALL ENTRIES IN @lt_product
*      WHERE Brand = @lt_product-Brand
*      INTO TABLE @DATA(lt_brand).

      "get item price
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE matnr = @lt_items_tmp-material AND
            valuation_area = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_price).

      "get item price varient
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_product_varientcpy
      WHERE matnr = @lt_product_varientcpy-product
      AND valuation_area = @lt_product_varientcpy-plant
      INTO TABLE @DATA(lt_price_varient).

      "Get season data
      SELECT material, season, season_collection
      FROM z_i_ret_priceplan_seasondata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE material = @lt_items_tmp-material
      INTO TABLE @DATA(lt_season).

      "Assign Season to items
*      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
*        READ TABLE lt_season INTO DATA(ls_season) WITH KEY material = <lf_item_tmp>-material.
*        IF sy-subrc = 0.
*          <lf_item_tmp>-season = ls_season-Season.
*        ENDIF.
*      ENDLOOP.
*      UNASSIGN: <lf_item_tmp>.

      SORT lt_price_varient BY valuation_area.
      DATA(lt_price_varienttmp) = lt_price_varient.
      CLEAR lt_price_varienttmp.

      " Sum up price varient data based on CrossPlantConfigurableProduct(Genaric Material)
      LOOP AT lt_price_varient INTO DATA(ls_material)
           GROUP BY ls_material-crossplantconfigurableproduct
           INTO DATA(lv_group_key).

        " Using VALUE constructor with inline data declarations
        DATA(ls_aggregated) = VALUE lty_price_varient(
          crossplantconfigurableproduct = lv_group_key
        ).

        " Modern syntax: LOOP AT GROUP to sum values
        LOOP AT GROUP lv_group_key INTO DATA(ls_group_member).
          ls_aggregated-salk3 += ls_group_member-salk3.
          ls_aggregated-lbkum += ls_group_member-lbkum.
          ls_aggregated-moving_price += ls_group_member-moving_price.
          ls_aggregated-standard_price += ls_group_member-standard_price.

          ls_aggregated-crossplantconfigurableproduct = ls_group_member-crossplantconfigurableproduct.
*          ls_aggregated-Matnr = ls_group_member-Matnr.
          ls_aggregated-valuation_area = ls_group_member-valuation_area.
          ls_aggregated-bwtar = ls_group_member-bwtar.
          ls_aggregated-lvorm = ls_group_member-lvorm.
          ls_aggregated-baseunit = ls_group_member-baseunit.
          ls_aggregated-site = ls_group_member-site.
          ls_aggregated-currency = ls_group_member-currency.
          ls_aggregated-price_control_indicator = ls_group_member-price_control_indicator.
          ls_aggregated-productcategory = ls_group_member-productcategory.
        ENDLOOP.

        " Append to result table
        APPEND ls_aggregated TO lt_price_varienttmp.

      ENDLOOP.

      "Copy aggregated varient price data to price table
      APPEND LINES OF lt_price_varienttmp TO lt_price.

      "Assign brand and brand text to items
      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
        READ TABLE lt_product INTO DATA(ls_product) WITH KEY product = <lf_item_tmp>-material.
        IF sy-subrc = 0.
          <lf_item_tmp>-product_category = ls_product-productcategory.
        ENDIF.
      ENDLOOP.
      UNASSIGN: <lf_item_tmp>.
    ENDIF.

    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp1>).
*      READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material.
*      IF sy-subrc = 0.
*        IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
*          DATA(lv_price) = ls_price-standard_price.
*        ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
*          lv_price = ls_price-moving_price.
*        ENDIF.
*      ENDIF.

      IF <lf_item_tmp1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material productcategory = '00'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            DATA(lv_price) = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ENDIF.
        ENDIF.
      ENDIF.

      IF <lf_item_tmp1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1) WITH KEY crossplantconfigurableproduct = <lf_item_tmp1>-material productcategory = '02'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            DATA(lv_price1) = ls_price-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price = ls_price1-moving_price.
          ENDIF.

          lv_price = ls_price1-salk3.
        ENDIF.
      ENDIF.

      "Remove leading zeros
*      lv_priceplan_id = |{  lv_priceplan_id ALPHA = OUT } |.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<lf_result_tmp>).
      IF <lf_result_tmp> IS ASSIGNED.
        <lf_result_tmp>-eventid = lv_priceplan_id.
        READ TABLE lt_season INTO DATA(ls_season) WITH KEY material = <lf_item_tmp1>-material.
        IF sy-subrc = 0.
          <lf_result_tmp>-season = ls_season-season.
          <lf_result_tmp>-phase = ls_season-season_collection.
        ENDIF.

*        <lf_result_tmp>-Brand = <lf_item_tmp1>-brand_txt.
        <lf_result_tmp>-linesonoffer = ''.
        <lf_result_tmp>-stockunitsofoffer = <lf_item_tmp1>-stock.

*        <lf_result_tmp>-StockCostofOffer = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = lv_price.
          ENDIF.
        ENDIF.


*        <lf_result_tmp>-OriginalRetailofOfferStock = <lf_item_tmp1>-stock * lv_price.
        <lf_result_tmp>-originalretailofofferstock = <lf_item_tmp1>-final_price.
        <lf_result_tmp>-discretailofofferstock = <lf_item_tmp1>-current_sales_price.
        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-averagediscount = ( <lf_result_tmp>-discretailofofferstock / <lf_result_tmp>-originalretailofofferstock ) - 1.
        ENDIF.
        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-offermargin = ( <lf_result_tmp>-originalretailofofferstock - <lf_result_tmp>-stockcostofoffer ) / <lf_result_tmp>-originalretailofofferstock.
        ENDIF.
        <lf_result_tmp>-mindiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-maxdiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-nooflinesatmaxdiscount = ''.
        <lf_result_tmp>-percentofofferatmaxdis = ''.

*        <lf_result_tmp>-TotalStockCost = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = lv_price.
          ENDIF.
        ENDIF.

        <lf_result_tmp>-preofferretailstock = ''.
        <lf_result_tmp>-preofferstockmargin = ''.
        <lf_result_tmp>-newretailstock = ''.
        <lf_result_tmp>-newstockmargin = ''.

*        Populate other fields as needed
        <lf_result_tmp>-currentpriceprecentage = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-initialpriceprecentage = <lf_item_tmp1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <lf_item_tmp1>, <lf_result_tmp>."

    "Aggregate data by brand
    LOOP AT lt_result_tmp INTO DATA(ls_data)
    GROUP BY ls_data-season INTO DATA(lv_brand_key).

      " First pass: Find the maximum stock unit for this brand group
      DATA(lv_max_stock) = REDUCE z_a_ret_priceplan_season-currentpriceprecentage(
                                    INIT max_val = CONV z_a_ret_priceplan_season-currentpriceprecentage( 0 )
                                    FOR <member> IN GROUP lv_brand_key
                                    NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                                                          THEN <member>-currentpriceprecentage
                                                          ELSE max_val ) ).

      " Sum all records for this brand using REDUCE
      DATA(ls_brand_summary) = REDUCE z_a_ret_priceplan_season(
        INIT summary = VALUE z_a_ret_priceplan_season( season = lv_brand_key )
        FOR <member> IN GROUP lv_brand_key
        NEXT summary-linesonoffer = summary-linesonoffer + 1
             summary-stockunitsofoffer = summary-stockunitsofoffer + <member>-stockunitsofoffer
             summary-stockcostofoffer = summary-stockcostofoffer + <member>-stockcostofoffer
             summary-originalretailofofferstock = summary-originalretailofofferstock + <member>-originalretailofofferstock
             summary-discretailofofferstock = summary-discretailofofferstock + <member>-discretailofofferstock
             summary-averagediscount = summary-averagediscount + <member>-averagediscount
*             summary-AverageDiscount = COND #( WHEN summary-AverageDiscount IS INITIAL
*                                               THEN <member>-AverageDiscount
*                                               ELSE ( ( summary-AverageDiscount * ( summary-LinesOnOffer - 1 ) ) + <member>-AverageDiscount ) / summary-LinesOnOffer )
             summary-totalstockcost = summary-totalstockcost + <member>-totalstockcost
             summary-preofferretailstock = summary-preofferretailstock + <member>-preofferretailstock
             summary-newretailstock = summary-newretailstock + <member>-newretailstock

             summary-maxdiscount = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-maxdiscount )
             summary-mindiscount = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-mindiscount )
             summary-nooflinesatmaxdiscount = COND #( WHEN <member>-currentpriceprecentage = lv_max_stock
                                                      THEN summary-nooflinesatmaxdiscount + 1
                                                      ELSE summary-nooflinesatmaxdiscount )
             summary-phase = <member>-phase
      ).

      APPEND ls_brand_summary TO lt_result.
    ENDLOOP.

    " Find maximum value first
    DATA(lv_max_value) = REDUCE i( INIT max = 0
                                  FOR <row> IN lt_result_tmp
                                  NEXT max = COND #( WHEN <row>-currentpriceprecentage > max
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE max ) ).

    " Find minimum value first
    DATA(lv_min_value) = REDUCE i( INIT min = 99999
                                  FOR <row> IN lt_result_tmp
                                  NEXT min = COND #( WHEN <row>-currentpriceprecentage < min
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE min ) ).

    " Count occurrences of maximum value
    DATA(lv_max_count) = REDUCE i( INIT count = 0
                                  FOR <row> IN lt_result_tmp
                                  WHERE ( currentpriceprecentage = lv_max_value )
                                  NEXT count = count + 1 ).

    "Calculate total row
    INSERT VALUE #(
        eventid = lv_priceplan_id
        season = 'Total'
        linesonoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-linesonoffer )
        stockunitsofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockunitsofoffer )
        stockcostofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockcostofoffer )
        originalretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-originalretailofofferstock )
        discretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-discretailofofferstock )
        totalstockcost = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-totalstockcost )
        preofferretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-preofferretailstock )
        newretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-newretailstock )
        nooflinesatmaxdiscount = lv_max_count
        mindiscount = lv_min_value
        maxdiscount = lv_max_value
    ) INTO lt_result INDEX 1.


    "Prepare final result
    LOOP AT lt_result INTO DATA(ls_result_tmp).
      IF sy-tabix = 1 AND ls_result_tmp-originalretailofofferstock IS NOT INITIAL.
        ls_result_tmp-averagediscount = ( ls_result_tmp-discretailofofferstock / ls_result_tmp-originalretailofofferstock ) - 1.
        ls_result_tmp-offermargin = ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-stockcostofoffer ) / ls_result_tmp-originalretailofofferstock.
      ENDIF.

      DATA(lv_newstock1) = ( ls_result_tmp-newretailstock - ls_result_tmp-stockcostofoffer ).
      DATA(lv_stock2) =  ( ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) ).
      IF lv_stock2 IS NOT INITIAL.
        DATA(lv_pass) = 0.
      ELSE.
        lv_pass = lv_newstock1 / lv_newstock1.
      ENDIF.

      APPEND VALUE #( %tky = keys[ 1 ]-%tky
                       %param = VALUE #( eventid = lv_priceplan_id
                                         season = ls_result_tmp-season
                                         phase = ls_result_tmp-phase
                                         linesonoffer = ls_result_tmp-linesonoffer
                                         stockunitsofoffer = ls_result_tmp-stockunitsofoffer
                                         stockcostofoffer = ls_result_tmp-stockcostofoffer
                                         originalretailofofferstock = ls_result_tmp-originalretailofofferstock
                                         discretailofofferstock = ls_result_tmp-discretailofofferstock
                                         averagediscount = ls_result_tmp-averagediscount
                                         offermargin = ls_result_tmp-offermargin
                                         mindiscount = ls_result_tmp-mindiscount
                                         maxdiscount = ls_result_tmp-maxdiscount
                                         nooflinesatmaxdiscount = ls_result_tmp-nooflinesatmaxdiscount
                                         percentofofferatmaxdis = ls_result_tmp-percentofofferatmaxdis
                                         totalstockcost = ls_result_tmp-stockcostofoffer
                                         preofferretailstock = ls_result_tmp-originalretailofofferstock
                                         preofferstockmargin = ls_result_tmp-preofferstockmargin
                                         newretailstock = ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) "ls_result_tmp-NewRetailStock
                                         newstockmargin = lv_pass
*                                         NewStockMargin = ( ls_result_tmp-NewRetailStock - ls_result_tmp-StockCostofOffer ) /
*                                         ( ls_result_tmp-OriginalRetailofOfferStock - ( ls_result_tmp-OriginalRetailofOfferStock - ls_result_tmp-DiscRetailofOfferStock ) )
                                      ) ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_depth_data."-------------------------------------------------------------------------------------------Get Depth Level Data

    DATA: lt_header     TYPE z_r_ret_priceheader,
          lt_result     TYPE STANDARD TABLE OF z_a_ret_priceplan_depth,
          lt_result_tmp TYPE STANDARD TABLE OF z_a_ret_priceplan_depth,
          lt_items      TYPE TABLE OF zst_ppd_det_item_sty,
          lt_items_tmp  TYPE TABLE OF zst_ppd_det_item_sty_cpy.

    DATA: lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid.

    TYPES: lty_price_varient TYPE z_i_ret_priceplan_stockdata.

    "Pick priceplan id from keys
    lv_priceplan_id = keys[ 1 ]-%tky.

    IF lv_priceplan_id IS NOT INITIAL.
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = lv_priceplan_id
        TABLES
          et_items        = lt_items.
    ENDIF.

    IF lt_items IS NOT INITIAL.
      lt_items_tmp = CORRESPONDING #( lt_items ).

      "Get product brand
      SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE product = @lt_items_tmp-material
      INTO TABLE @DATA(lt_product).

      SELECT i_product~product, brand, productcategory, plant
      FROM i_product
      INNER JOIN z_a_ret_priceplan_plantdata ON z_a_ret_priceplan_plantdata~product = i_product~product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE crossplantconfigurableproduct = @lt_items_tmp-material
            AND plant = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_product_varientcpy).
*
*      "Get brand text
*      SELECT Brand, brandname
*      FROM I_BrandText
*      FOR ALL ENTRIES IN @lt_product
*      WHERE Brand = @lt_product-Brand
*      INTO TABLE @DATA(lt_brand).

      "get item price
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE matnr = @lt_items_tmp-material AND
            valuation_area = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_price).

      "get item price varient
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_product_varientcpy
      WHERE matnr = @lt_product_varientcpy-product
      AND valuation_area = @lt_product_varientcpy-plant
      INTO TABLE @DATA(lt_price_varient).

      "Get season data
      SELECT material, season, season_collection
      FROM z_i_ret_priceplan_seasondata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE material = @lt_items_tmp-material
      INTO TABLE @DATA(lt_season).

      "Assign Season to items
*      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
*        READ TABLE lt_season INTO DATA(ls_season) WITH KEY material = <lf_item_tmp>-material.
*        IF sy-subrc = 0.
*          <lf_item_tmp>-season = ls_season-Season.
*        ENDIF.
*      ENDLOOP.
*      UNASSIGN: <lf_item_tmp>.

      SORT lt_price_varient BY valuation_area.
      DATA(lt_price_varienttmp) = lt_price_varient.
      CLEAR lt_price_varienttmp.

      " Sum up price varient data based on CrossPlantConfigurableProduct(Genaric Material)
      LOOP AT lt_price_varient INTO DATA(ls_material)
           GROUP BY ls_material-crossplantconfigurableproduct
           INTO DATA(lv_group_key).

        " Using VALUE constructor with inline data declarations
        DATA(ls_aggregated) = VALUE lty_price_varient(
          crossplantconfigurableproduct = lv_group_key
        ).

        " Modern syntax: LOOP AT GROUP to sum values
        LOOP AT GROUP lv_group_key INTO DATA(ls_group_member).
          ls_aggregated-salk3 += ls_group_member-salk3.
          ls_aggregated-lbkum += ls_group_member-lbkum.
          ls_aggregated-moving_price += ls_group_member-moving_price.
          ls_aggregated-standard_price += ls_group_member-standard_price.

          ls_aggregated-crossplantconfigurableproduct = ls_group_member-crossplantconfigurableproduct.
*          ls_aggregated-Matnr = ls_group_member-Matnr.
          ls_aggregated-valuation_area = ls_group_member-valuation_area.
          ls_aggregated-bwtar = ls_group_member-bwtar.
          ls_aggregated-lvorm = ls_group_member-lvorm.
          ls_aggregated-baseunit = ls_group_member-baseunit.
          ls_aggregated-site = ls_group_member-site.
          ls_aggregated-currency = ls_group_member-currency.
          ls_aggregated-price_control_indicator = ls_group_member-price_control_indicator.
          ls_aggregated-productcategory = ls_group_member-productcategory.
        ENDLOOP.

        " Append to result table
        APPEND ls_aggregated TO lt_price_varienttmp.
      ENDLOOP.

      "Copy aggregated varient price data to price table
      APPEND LINES OF lt_price_varienttmp TO lt_price.

      "Assign brand and brand text to items
      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
        READ TABLE lt_product INTO DATA(ls_product) WITH KEY product = <lf_item_tmp>-material.
        IF sy-subrc = 0.
          <lf_item_tmp>-product_category = ls_product-productcategory.
        ENDIF.
      ENDLOOP.
      UNASSIGN: <lf_item_tmp>.
    ENDIF.

    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp1>).
*      READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material.
*      IF sy-subrc = 0.
*        IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
*          DATA(lv_price) = ls_price-standard_price.
*        ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
*          lv_price = ls_price-moving_price.
*        ENDIF.
*      ENDIF.

      IF <lf_item_tmp1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material productcategory = '00'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            DATA(lv_price) = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ENDIF.
        ENDIF.
      ENDIF.

      IF <lf_item_tmp1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1) WITH KEY crossplantconfigurableproduct = <lf_item_tmp1>-material productcategory = '02'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            DATA(lv_price1) = ls_price-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price = ls_price1-moving_price.
          ENDIF.

          lv_price = ls_price1-salk3.
        ENDIF.
      ENDIF.

      "Remove leading zeros
*      lv_priceplan_id = |{  lv_priceplan_id ALPHA = OUT } |.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<lf_result_tmp>).
      IF <lf_result_tmp> IS ASSIGNED.
        <lf_result_tmp>-eventid = lv_priceplan_id.

        IF <lf_item_tmp1>-perc_change_curr_price BETWEEN 0 AND 10.
          <lf_result_tmp>-depth = '0-10'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 11 AND 20.
          <lf_result_tmp>-depth = '10-20'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 21 AND 30.
          <lf_result_tmp>-depth = '20-30'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 31 AND 40.
          <lf_result_tmp>-depth = '30-40'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 41 AND 50.
          <lf_result_tmp>-depth = '40-50'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 51 AND 60.
          <lf_result_tmp>-depth = '50-60'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 61 AND 70.
          <lf_result_tmp>-depth = '60-70'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 71 AND 80.
          <lf_result_tmp>-depth = '70-80'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 81 AND 90.
          <lf_result_tmp>-depth = '80-90'.
        ELSEIF <lf_item_tmp1>-perc_change_curr_price BETWEEN 91 AND 100.
          <lf_result_tmp>-depth = '90-100'.
        ENDIF.

        <lf_result_tmp>-linesonoffer = ''.
        <lf_result_tmp>-stockunitsofoffer = <lf_item_tmp1>-stock.

*        <lf_result_tmp>-StockCostofOffer = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = lv_price.
          ENDIF.
        ENDIF.

*        <lf_result_tmp>-OriginalRetailofOfferStock = <lf_item_tmp1>-stock * lv_price.
        <lf_result_tmp>-originalretailofofferstock = <lf_item_tmp1>-final_price.
        <lf_result_tmp>-discretailofofferstock = <lf_item_tmp1>-current_sales_price.
        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-averagediscount = ( <lf_result_tmp>-discretailofofferstock / <lf_result_tmp>-originalretailofofferstock ) - 1.
        ENDIF.

        IF <lf_result_tmp>-originalretailofofferstock > 0.
          <lf_result_tmp>-offermargin = ( <lf_result_tmp>-originalretailofofferstock - <lf_result_tmp>-stockcostofoffer ) / <lf_result_tmp>-originalretailofofferstock.
        ENDIF.
        <lf_result_tmp>-mindiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-maxdiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-nooflinesatmaxdiscount = ''.
        <lf_result_tmp>-percentofofferatmaxdis = ''.

*        <lf_result_tmp>-TotalStockCost = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = lv_price.
          ENDIF.
        ENDIF.

        <lf_result_tmp>-preofferretailstock = ''.
        <lf_result_tmp>-preofferstockmargin = ''.
        <lf_result_tmp>-newretailstock = ''.
        <lf_result_tmp>-newstockmargin = ''.

*        Populate other fields as needed
        <lf_result_tmp>-currentpriceprecentage = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-initialpriceprecentage = <lf_item_tmp1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <lf_item_tmp1>, <lf_result_tmp>."

    "Aggregate data by brand
    LOOP AT lt_result_tmp INTO DATA(ls_data)
    GROUP BY ls_data-depth INTO DATA(lv_brand_key).

      " First pass: Find the maximum stock unit for this brand group
      DATA(lv_max_stock) = REDUCE z_a_ret_priceplan_depth-currentpriceprecentage(
                                    INIT max_val = CONV z_a_ret_priceplan_depth-currentpriceprecentage( 0 )
                                    FOR <member> IN GROUP lv_brand_key
                                    NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                                                          THEN <member>-currentpriceprecentage
                                                          ELSE max_val ) ).

      " Sum all records for this brand using REDUCE
      DATA(ls_brand_summary) = REDUCE z_a_ret_priceplan_depth(
        INIT summary = VALUE z_a_ret_priceplan_depth( depth = lv_brand_key )
        FOR <member> IN GROUP lv_brand_key
        NEXT summary-linesonoffer = summary-linesonoffer + 1
             summary-stockunitsofoffer = summary-stockunitsofoffer + <member>-stockunitsofoffer
             summary-stockcostofoffer = summary-stockcostofoffer + <member>-stockcostofoffer
             summary-originalretailofofferstock = summary-originalretailofofferstock + <member>-originalretailofofferstock
             summary-discretailofofferstock = summary-discretailofofferstock + <member>-discretailofofferstock
             summary-averagediscount = summary-averagediscount + <member>-averagediscount
*             summary-AverageDiscount = COND #( WHEN summary-AverageDiscount IS INITIAL
*                                               THEN <member>-AverageDiscount
*                                               ELSE ( ( summary-AverageDiscount * ( summary-LinesOnOffer - 1 ) ) + <member>-AverageDiscount ) / summary-LinesOnOffer )
             summary-totalstockcost = summary-totalstockcost + <member>-totalstockcost
             summary-preofferretailstock = summary-preofferretailstock + <member>-preofferretailstock
             summary-newretailstock = summary-newretailstock + <member>-newretailstock

             summary-maxdiscount = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-maxdiscount )
             summary-mindiscount = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-mindiscount )
             summary-nooflinesatmaxdiscount = COND #( WHEN <member>-currentpriceprecentage = lv_max_stock
                                                      THEN summary-nooflinesatmaxdiscount + 1
                                                      ELSE summary-nooflinesatmaxdiscount )
      ).

      APPEND ls_brand_summary TO lt_result.
    ENDLOOP.

    " Find maximum value first
    DATA(lv_max_value) = REDUCE i( INIT max = 0
                                  FOR <row> IN lt_result_tmp
                                  NEXT max = COND #( WHEN <row>-currentpriceprecentage > max
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE max ) ).

    " Find minimum value first
    DATA(lv_min_value) = REDUCE i( INIT min = 99999
                                  FOR <row> IN lt_result_tmp
                                  NEXT min = COND #( WHEN <row>-currentpriceprecentage < min
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE min ) ).

    " Count occurrences of maximum value
    DATA(lv_max_count) = REDUCE i( INIT count = 0
                                  FOR <row> IN lt_result_tmp
                                  WHERE ( currentpriceprecentage = lv_max_value )
                                  NEXT count = count + 1 ).
    DATA: lv_newstockmargin   TYPE p,
          lv_newstockmargin_d TYPE p.

    "Calculate total row
    INSERT VALUE #(
        eventid = lv_priceplan_id
        depth = 'Total'
        linesonoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-linesonoffer )
        stockunitsofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockunitsofoffer )
        stockcostofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockcostofoffer )
        originalretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-originalretailofofferstock )
        discretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-discretailofofferstock )
        totalstockcost = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-totalstockcost )
        preofferretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-preofferretailstock )
        newretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-newretailstock )
        nooflinesatmaxdiscount = lv_max_count
        mindiscount = lv_min_value
        maxdiscount = lv_max_value
    ) INTO lt_result INDEX 1.


    "Prepare final result
    LOOP AT lt_result INTO DATA(ls_result_tmp).
      IF sy-tabix = 1.
        IF ls_result_tmp-originalretailofofferstock > 0.
          ls_result_tmp-averagediscount = ( ls_result_tmp-discretailofofferstock / ls_result_tmp-originalretailofofferstock ) - 1.
        ENDIF.

        IF ls_result_tmp-originalretailofofferstock > 0.
          ls_result_tmp-offermargin = ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-stockcostofoffer ) / ls_result_tmp-originalretailofofferstock.
        ENDIF.
      ENDIF.

      lv_newstockmargin_d = ( ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) ).
      IF lv_newstockmargin_d > 0.
        lv_newstockmargin = ( ls_result_tmp-newretailstock - ls_result_tmp-stockcostofoffer ) / lv_newstockmargin_d.
      ENDIF.

      APPEND VALUE #( %tky = keys[ 1 ]-%tky
                       %param = VALUE #( eventid = lv_priceplan_id
                                         depth = ls_result_tmp-depth
                                         linesonoffer = ls_result_tmp-linesonoffer
                                         stockunitsofoffer = ls_result_tmp-stockunitsofoffer
                                         stockcostofoffer = ls_result_tmp-stockcostofoffer
                                         originalretailofofferstock = ls_result_tmp-originalretailofofferstock
                                         discretailofofferstock = ls_result_tmp-discretailofofferstock
                                         averagediscount = ls_result_tmp-averagediscount
                                         offermargin = ls_result_tmp-offermargin
                                         mindiscount = ls_result_tmp-mindiscount
                                         maxdiscount = ls_result_tmp-maxdiscount
                                         nooflinesatmaxdiscount = ls_result_tmp-nooflinesatmaxdiscount
                                         percentofofferatmaxdis = ls_result_tmp-percentofofferatmaxdis
                                         totalstockcost = ls_result_tmp-stockcostofoffer
                                         preofferretailstock = ls_result_tmp-originalretailofofferstock
                                         preofferstockmargin = ls_result_tmp-preofferstockmargin
                                         newretailstock = ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) "ls_result_tmp-NewRetailStock
                                         newstockmargin = lv_newstockmargin
                                      ) ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_consoli_data."-------------------------------------------------------------------------------------------Get Consolidated Data

    DATA: lt_header     TYPE z_r_ret_priceheader,
          lt_result     TYPE STANDARD TABLE OF z_a_ret_priceplan_season,
          lt_result_tmp TYPE STANDARD TABLE OF z_a_ret_priceplan_season,
          lt_items      TYPE TABLE OF zst_ppd_det_item_sty,
          lt_items_tmp  TYPE TABLE OF zst_ppd_det_item_sty_cpy.

    DATA: lv_priceplan_id TYPE z_a_ret_priceplan_brand-eventid.

    TYPES: lty_price_varient TYPE z_i_ret_priceplan_stockdata.

    "Pick priceplan id from keys
    lv_priceplan_id = keys[ 1 ]-%tky.

    IF lv_priceplan_id IS NOT INITIAL.
      CALL FUNCTION 'ZFM_GET_MARKDOWN_DETAIL'
        EXPORTING
          iv_priceplan_id = lv_priceplan_id
        TABLES
          et_items        = lt_items.
    ENDIF.

    IF lt_items IS NOT INITIAL.
      lt_items_tmp = CORRESPONDING #( lt_items ).

      "Get product brand
      SELECT product, brand, productcategory, crossplantconfigurableproduct
      FROM i_product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE product = @lt_items_tmp-material
      INTO TABLE @DATA(lt_product).

      SELECT i_product~product, brand, productcategory, plant
      FROM i_product
      INNER JOIN z_a_ret_priceplan_plantdata ON z_a_ret_priceplan_plantdata~product = i_product~product
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE crossplantconfigurableproduct = @lt_items_tmp-material
            AND plant = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_product_varientcpy).

      "get item price
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE matnr = @lt_items_tmp-material AND
            valuation_area = @lt_items_tmp-plant
      INTO TABLE @DATA(lt_price).

      "get item price varient
      SELECT *
      FROM z_i_ret_priceplan_stockdata
      FOR ALL ENTRIES IN @lt_product_varientcpy
      WHERE matnr = @lt_product_varientcpy-product
      AND valuation_area = @lt_product_varientcpy-plant
      INTO TABLE @DATA(lt_price_varient).

      "Get season data
      SELECT material, season, season_collection
      FROM z_i_ret_priceplan_seasondata
      FOR ALL ENTRIES IN @lt_items_tmp
      WHERE material = @lt_items_tmp-material
      INTO TABLE @DATA(lt_season).

      "Assign Season to items
*      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
*        READ TABLE lt_season INTO DATA(ls_season) WITH KEY material = <lf_item_tmp>-material.
*        IF sy-subrc = 0.
*          <lf_item_tmp>-season = ls_season-Season.
*        ENDIF.
*      ENDLOOP.
*      UNASSIGN: <lf_item_tmp>.

      SORT lt_price_varient BY valuation_area.
      DATA(lt_price_varienttmp) = lt_price_varient.
      CLEAR lt_price_varienttmp.

      " Sum up price varient data based on CrossPlantConfigurableProduct(Genaric Material)
      LOOP AT lt_price_varient INTO DATA(ls_material)
           GROUP BY ls_material-crossplantconfigurableproduct
           INTO DATA(lv_group_key).

        " Using VALUE constructor with inline data declarations
        DATA(ls_aggregated) = VALUE lty_price_varient(
          crossplantconfigurableproduct = lv_group_key
        ).

        " Modern syntax: LOOP AT GROUP to sum values
        LOOP AT GROUP lv_group_key INTO DATA(ls_group_member).
          ls_aggregated-salk3 += ls_group_member-salk3.
          ls_aggregated-lbkum += ls_group_member-lbkum.
          ls_aggregated-moving_price += ls_group_member-moving_price.
          ls_aggregated-standard_price += ls_group_member-standard_price.

          ls_aggregated-crossplantconfigurableproduct = ls_group_member-crossplantconfigurableproduct.
*          ls_aggregated-Matnr = ls_group_member-Matnr.
          ls_aggregated-valuation_area = ls_group_member-valuation_area.
          ls_aggregated-bwtar = ls_group_member-bwtar.
          ls_aggregated-lvorm = ls_group_member-lvorm.
          ls_aggregated-baseunit = ls_group_member-baseunit.
          ls_aggregated-site = ls_group_member-site.
          ls_aggregated-currency = ls_group_member-currency.
          ls_aggregated-price_control_indicator = ls_group_member-price_control_indicator.
          ls_aggregated-productcategory = ls_group_member-productcategory.
        ENDLOOP.

        " Append to result table
        APPEND ls_aggregated TO lt_price_varienttmp.
      ENDLOOP.

      "Copy aggregated varient price data to price table
      APPEND LINES OF lt_price_varienttmp TO lt_price.

      "Assign brand and brand text to items
      LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp>).
        READ TABLE lt_product INTO DATA(ls_product) WITH KEY product = <lf_item_tmp>-material.
        IF sy-subrc = 0.
          <lf_item_tmp>-product_category = ls_product-productcategory.
        ENDIF.
      ENDLOOP.
      UNASSIGN: <lf_item_tmp>.


    ENDIF.

    LOOP AT lt_items_tmp ASSIGNING FIELD-SYMBOL(<lf_item_tmp1>).
*      READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material.
*      IF sy-subrc = 0.
*        IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
*          DATA(lv_price) = ls_price-standard_price.
*        ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
*          lv_price = ls_price-moving_price.
*        ENDIF.
*      ENDIF.

      IF <lf_item_tmp1>-product_category = '00'.
        READ TABLE lt_price INTO DATA(ls_price) WITH KEY matnr = <lf_item_tmp1>-material productcategory = '00'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price-standard_price IS NOT INITIAL.
            DATA(lv_price) = ls_price-standard_price.
          ELSEIF ls_price-price_control_indicator = 'V' AND ls_price-moving_price IS NOT INITIAL.
            lv_price = ls_price-moving_price.
          ENDIF.
        ENDIF.
      ENDIF.

      IF <lf_item_tmp1>-product_category = '01'.
        READ TABLE lt_price INTO DATA(ls_price1) WITH KEY crossplantconfigurableproduct = <lf_item_tmp1>-material productcategory = '02'.
        IF sy-subrc = 0.
          IF ls_price-price_control_indicator = 'S' AND ls_price1-standard_price IS NOT INITIAL.
            DATA(lv_price1) = ls_price-standard_price.
          ELSEIF ls_price1-price_control_indicator = 'V' AND ls_price1-moving_price IS NOT INITIAL.
            lv_price = ls_price1-moving_price.
          ENDIF.

          lv_price = ls_price1-salk3.
        ENDIF.
      ENDIF.

      "Remove leading zeros
*      lv_priceplan_id = |{  lv_priceplan_id ALPHA = OUT } |.
      SHIFT lv_priceplan_id LEFT DELETING LEADING '0'.

      APPEND INITIAL LINE TO lt_result_tmp ASSIGNING FIELD-SYMBOL(<lf_result_tmp>).
      IF <lf_result_tmp> IS ASSIGNED.
        <lf_result_tmp>-eventid = lv_priceplan_id.
        READ TABLE lt_season INTO DATA(ls_season) WITH KEY material = <lf_item_tmp1>-material.
        IF sy-subrc = 0.
          <lf_result_tmp>-season = ls_season-season.
          <lf_result_tmp>-phase = ls_season-season_collection.
        ENDIF.

*        <lf_result_tmp>-Brand = <lf_item_tmp1>-brand_txt.
        <lf_result_tmp>-linesonoffer = ''.
        <lf_result_tmp>-stockunitsofoffer = <lf_item_tmp1>-stock.

*        <lf_result_tmp>-StockCostofOffer = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-stockcostofoffer = lv_price.
          ENDIF.
        ENDIF.

*        <lf_result_tmp>-OriginalRetailofOfferStock = <lf_item_tmp1>-stock * lv_price.
        <lf_result_tmp>-originalretailofofferstock = <lf_item_tmp1>-final_price.
        <lf_result_tmp>-discretailofofferstock = <lf_item_tmp1>-current_sales_price.
        IF <lf_result_tmp>-originalretailofofferstock IS NOT INITIAL.
          <lf_result_tmp>-averagediscount = ( <lf_result_tmp>-discretailofofferstock / <lf_result_tmp>-originalretailofofferstock ) - 1.
        ENDIF.

        IF <lf_result_tmp>-originalretailofofferstock > 0.
          <lf_result_tmp>-offermargin = ( <lf_result_tmp>-originalretailofofferstock - <lf_result_tmp>-stockcostofoffer ) / <lf_result_tmp>-originalretailofofferstock.
        ENDIF.
        <lf_result_tmp>-mindiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-maxdiscount = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-nooflinesatmaxdiscount = ''.
        <lf_result_tmp>-percentofofferatmaxdis = ''.

*        <lf_result_tmp>-TotalStockCost = <lf_item_tmp1>-stock * lv_price.
        IF <lf_item_tmp1>-product_category = '00'.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = <lf_item_tmp1>-stock * lv_price.
          ENDIF.
        ELSE.
          IF <lf_result_tmp>-stockunitsofoffer IS NOT INITIAL.
            <lf_result_tmp>-totalstockcost = lv_price.
          ENDIF.
        ENDIF.

        <lf_result_tmp>-preofferretailstock = ''.
        <lf_result_tmp>-preofferstockmargin = ''.
        <lf_result_tmp>-newretailstock = ''.
        <lf_result_tmp>-newstockmargin = ''.

*        Populate other fields as needed
        <lf_result_tmp>-currentpriceprecentage = <lf_item_tmp1>-perc_change_curr_price.
        <lf_result_tmp>-initialpriceprecentage = <lf_item_tmp1>-perc_change_initial_price.
      ENDIF.
    ENDLOOP.
    UNASSIGN: <lf_item_tmp1>, <lf_result_tmp>."

    "Aggregate data by brand
    LOOP AT lt_result_tmp INTO DATA(ls_data)
    GROUP BY ls_data-season INTO DATA(lv_brand_key).

      " First pass: Find the maximum stock unit for this brand group
      DATA(lv_max_stock) = REDUCE z_a_ret_priceplan_season-currentpriceprecentage(
                                    INIT max_val = CONV z_a_ret_priceplan_season-currentpriceprecentage( 0 )
                                    FOR <member> IN GROUP lv_brand_key
                                    NEXT max_val = COND #( WHEN <member>-currentpriceprecentage > max_val
                                                          THEN <member>-currentpriceprecentage
                                                          ELSE max_val ) ).

      " Sum all records for this brand using REDUCE
      DATA(ls_brand_summary) = REDUCE z_a_ret_priceplan_season(
        INIT summary = VALUE z_a_ret_priceplan_season( season = lv_brand_key )
        FOR <member> IN GROUP lv_brand_key
        NEXT summary-linesonoffer = summary-linesonoffer + 1
             summary-stockunitsofoffer = summary-stockunitsofoffer + <member>-stockunitsofoffer
             summary-stockcostofoffer = summary-stockcostofoffer + <member>-stockcostofoffer
             summary-originalretailofofferstock = summary-originalretailofofferstock + <member>-originalretailofofferstock
             summary-discretailofofferstock = summary-discretailofofferstock + <member>-discretailofofferstock
             summary-averagediscount = summary-averagediscount + <member>-averagediscount
*             summary-AverageDiscount = COND #( WHEN summary-AverageDiscount IS INITIAL
*                                               THEN <member>-AverageDiscount
*                                               ELSE ( ( summary-AverageDiscount * ( summary-LinesOnOffer - 1 ) ) + <member>-AverageDiscount ) / summary-LinesOnOffer )
             summary-totalstockcost = summary-totalstockcost + <member>-totalstockcost
             summary-preofferretailstock = summary-preofferretailstock + <member>-preofferretailstock
             summary-newretailstock = summary-newretailstock + <member>-newretailstock

             summary-maxdiscount = COND #( WHEN <member>-currentpriceprecentage > summary-maxdiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-maxdiscount )
             summary-mindiscount = COND #( WHEN <member>-currentpriceprecentage < summary-mindiscount
                                           THEN <member>-currentpriceprecentage
                                           ELSE summary-mindiscount )
             summary-nooflinesatmaxdiscount = COND #( WHEN <member>-currentpriceprecentage = lv_max_stock
                                                      THEN summary-nooflinesatmaxdiscount + 1
                                                      ELSE summary-nooflinesatmaxdiscount )
      ).

      APPEND ls_brand_summary TO lt_result.
    ENDLOOP.

    " Find maximum value first
    DATA(lv_max_value) = REDUCE i( INIT max = 0
                                  FOR <row> IN lt_result_tmp
                                  NEXT max = COND #( WHEN <row>-currentpriceprecentage > max
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE max ) ).

    " Find minimum value first
    DATA(lv_min_value) = REDUCE i( INIT min = 99999
                                  FOR <row> IN lt_result_tmp
                                  NEXT min = COND #( WHEN <row>-currentpriceprecentage < min
                                                   THEN <row>-currentpriceprecentage
                                                   ELSE min ) ).

    " Count occurrences of maximum value
    DATA(lv_max_count) = REDUCE i( INIT count = 0
                                  FOR <row> IN lt_result_tmp
                                  WHERE ( currentpriceprecentage = lv_max_value )
                                  NEXT count = count + 1 ).
    DATA: lv_newstockmargin   TYPE p,
          lv_newstockmargin_d TYPE p.

    "Calculate total row
    INSERT VALUE #(
        eventid = lv_priceplan_id
        season = 'Total'
        linesonoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-linesonoffer )
        stockunitsofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockunitsofoffer )
        stockcostofoffer = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-stockcostofoffer )
        originalretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-originalretailofofferstock )
        discretailofofferstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-discretailofofferstock )
        totalstockcost = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-totalstockcost )
        preofferretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-preofferretailstock )
        newretailstock = REDUCE i( INIT sum = 0 FOR <row> IN lt_result NEXT sum = sum + <row>-newretailstock )
        nooflinesatmaxdiscount = lv_max_count
        mindiscount = lv_min_value
        maxdiscount = lv_max_value
    ) INTO lt_result INDEX 1.


    "Prepare final result
    LOOP AT lt_result INTO DATA(ls_result_tmp).
      IF sy-tabix = 1.
        IF ls_result_tmp-originalretailofofferstock > 0.
          ls_result_tmp-averagediscount = ( ls_result_tmp-discretailofofferstock / ls_result_tmp-originalretailofofferstock ) - 1.
        ENDIF.

        IF ls_result_tmp-originalretailofofferstock > 0.
          ls_result_tmp-offermargin = ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-stockcostofoffer ) / ls_result_tmp-originalretailofofferstock.
        ENDIF.
*      ENDIF.
        lv_newstockmargin_d = ( ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) ).
        IF lv_newstockmargin_d > 0.
          lv_newstockmargin = ( ls_result_tmp-newretailstock - ls_result_tmp-stockcostofoffer ) / lv_newstockmargin_d.
        ENDIF.

        APPEND VALUE #( %tky = keys[ 1 ]-%tky
                         %param = VALUE #( eventid = lv_priceplan_id
                                           linesonoffer = ls_result_tmp-linesonoffer
                                           stockunitsofoffer = ls_result_tmp-stockunitsofoffer
                                           stockcostofoffer = ls_result_tmp-stockcostofoffer
                                           originalretailofofferstock = ls_result_tmp-originalretailofofferstock
                                           discretailofofferstock = ls_result_tmp-discretailofofferstock
                                           averagediscount = ls_result_tmp-averagediscount
                                           offermargin = ls_result_tmp-offermargin
                                           mindiscount = ls_result_tmp-mindiscount
                                           maxdiscount = ls_result_tmp-maxdiscount
                                           nooflinesatmaxdiscount = ls_result_tmp-nooflinesatmaxdiscount
                                           percentofofferatmaxdis = ls_result_tmp-percentofofferatmaxdis
                                           totalstockcost = ls_result_tmp-stockcostofoffer
                                           preofferretailstock = ls_result_tmp-originalretailofofferstock
                                           preofferstockmargin = ls_result_tmp-preofferstockmargin
                                           newretailstock = ls_result_tmp-originalretailofofferstock - ( ls_result_tmp-originalretailofofferstock - ls_result_tmp-discretailofofferstock ) "ls_result_tmp-NewRetailStock
                                           newstockmargin = lv_newstockmargin
                                        ) ) TO result.
      ELSE.
        EXIT.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ret_priceheader DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ret_priceheader IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
