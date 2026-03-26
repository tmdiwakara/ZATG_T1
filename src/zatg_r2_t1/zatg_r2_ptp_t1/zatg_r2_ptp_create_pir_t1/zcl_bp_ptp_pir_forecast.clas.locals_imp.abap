CLASS lhc_pir DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR pir RESULT result.
    METHODS generatepir FOR MODIFY
      IMPORTING keys FOR ACTION pir~generatepir.

ENDCLASS.

CLASS lhc_pir IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD generatepir.
    DATA: lt_params       TYPE STANDARD TABLE OF z_a_ptp_generatepir_param,
          lt_pir_forecast TYPE zpir_header_tt,
          lr_mtart        TYPE RANGE OF mtart,
          lr_matnr        TYPE zarticale_t,
          lr_werks        TYPE zplant_t,
          er_matlist      TYPE zfrcst_matnr_t,
          lr_product      TYPE RANGE OF matnr,
          lr_plant        TYPE RANGE OF werks_d,
          lv_status(75)   TYPE c.

    LOOP AT keys INTO DATA(key).
      APPEND key-%param TO lt_params.
    ENDLOOP.


    IF lt_params IS INITIAL.
      RETURN.
    ENDIF.
    " getting unique material and plant list
    CLEAR lr_product.
    lr_product = VALUE #(
      FOR ls_param IN lt_params
      ( sign = 'I' option = 'EQ'  low = ls_param-product ) ).
    SORT lr_product.
    DELETE ADJACENT DUPLICATES FROM lr_product COMPARING ALL FIELDS.
    DELETE lr_product[] WHERE low IS INITIAL.

    CLEAR lr_plant.
    lr_plant = VALUE #(
      FOR ls_param IN lt_params
      ( sign = 'I' option = 'EQ'  low = ls_param-plant ) ).
    SORT lr_plant.
    DELETE ADJACENT DUPLICATES FROM lr_plant COMPARING ALL FIELDS.
    DELETE lr_plant[] WHERE low IS INITIAL.


    "get the material type from parameter table
    SELECT propertyval1
    FROM z_i_ca_parameter
    WHERE ricefid = 'PTP-E0010'
     AND actioncode = 'MAT_TYPE'
     AND propname1 = 'TYPE1'
     AND propname2 = 'ACTIVE'
    INTO TABLE @DATA(lt_mattype).

    IF sy-subrc = 0 AND lt_mattype IS NOT INITIAL.
      CLEAR lr_mtart.
      lr_mtart = VALUE #( FOR ls_mattype IN lt_mattype
                           ( sign   = 'I'
                             option = 'EQ'
                             low    = ls_mattype-propertyval1 ) ).
    ENDIF.

    "get material types
    SELECT material, plant, material_type
     FROM z_i_ptp_material_plant
    WHERE material IN @lr_product
      AND plant IN @lr_plant
     INTO TABLE @DATA(lt_mat_types).

    DATA(lt_matlist) = lt_mat_types.
    DELETE lt_matlist WHERE material_type NOT IN lr_mtart.

    "call the RFC FM and get the forecasting data
    IF lt_matlist IS NOT INITIAL.
      CLEAR lr_matnr.
      lr_matnr = VALUE #(
        FOR ls_matlist IN lt_matlist
        ( matnr = ls_matlist-material ) ).
      SORT lr_matnr.
      DELETE ADJACENT DUPLICATES FROM lr_matnr COMPARING ALL FIELDS.

      CLEAR lr_werks.
      lr_werks = VALUE #(
        FOR ls_matlist IN lt_matlist
        ( werks = ls_matlist-plant ) ).
      SORT lr_werks.
      DELETE ADJACENT DUPLICATES FROM lr_werks COMPARING ALL FIELDS.

      CALL METHOD zcl_ptp_read_artcl_forcst_car=>reading_forecast_dt
        EXPORTING
          it_matnr          = lr_matnr
          it_plant          = lr_werks
        IMPORTING
          et_matnr_forecast = er_matlist
          ev_status         = lv_status.
    ENDIF.

    IF er_matlist IS NOT INITIAL.
      "create PIR for returned material.
      CLEAR lt_pir_forecast.
      lt_pir_forecast = VALUE #(
        FOR ls_materials IN er_matlist
        ( product       = ls_materials-matnr
          plant         = ls_materials-werks
          periodtype    = ls_materials-entli
          period        = ls_materials-perxx
          plannedquantity = ls_materials-menge
          unit            = ls_materials-meins
        ) ).

    ENDIF.

     "create PIR, Update the Log table(ZPIR_LOG and SLG1), send mail to the users
    zcl_ptp_pir_manipulation=>create_pir( it_pir_infos = lt_pir_forecast ).

*    "allocating materials to MRP run
    CLEAR lr_product[].
    lr_product = VALUE #( FOR ls_mat_types IN lt_mat_types
                             ( sign   = 'I'
                               option = 'EQ'
                               low    = ls_mat_types-material ) ).
    SORT lr_product.
    DELETE ADJACENT DUPLICATES FROM lr_product COMPARING ALL FIELDS.

    "allocating plant
    CLEAR lr_plant[].
    lr_plant = VALUE #( FOR ls_mat_types IN lt_mat_types
                           ( sign   = 'I'
                             option = 'EQ'
                             low    = ls_mat_types-plant ) ).
    SORT lr_plant.
    DELETE ADJACENT DUPLICATES FROM lr_plant COMPARING ALL FIELDS.

    DATA: lr_mrp_contrl TYPE zcommon_range_tt,
          lr_mat_scope  TYPE zcommon_range_tt,
          lr_schedul    TYPE zcommon_range_tt,
          lr_plan_mode  TYPE zcommon_range_tt,
          iv_regen_plan TYPE c.

    CLEAR lr_mrp_contrl[].
    lr_mrp_contrl = VALUE #( FOR ls_params IN lt_params
                           ( sign   = 'I'
                             option = 'EQ'
                             low    = ls_params-mrpcontroller ) ).
*
    CLEAR lr_mat_scope[].
    lr_mat_scope = VALUE #( FOR ls_params IN lt_params
                           ( sign   = 'I'
                             option = 'EQ'
                             low    = ls_params-materialscope ) ).
*

    CLEAR lr_schedul[].
    lr_schedul = VALUE #( FOR ls_params IN lt_params
                           ( sign   = 'I'
                             option = 'EQ'
                             low    = ls_params-schedul ) ).
*
    CLEAR lr_plan_mode[].
    lr_plan_mode = VALUE #( FOR ls_params IN lt_params
                           ( sign   = 'I'
                             option = 'EQ'
                             low    = ls_params-planningmode ) ).
*
    IF line_exists( lt_params[ regenpln = abap_true ] ) .
      iv_regen_plan = abap_true.
    ENDIF.

    IF lr_plant IS NOT INITIAL OR lr_product IS NOT INITIAL.
      " MRP Execution
      CALL METHOD zcl_ptp_pir_manipulation=>run_mrp_md01n
        EXPORTING
          ir_werks      = lr_plant              " Range for Plant
          ir_matnr      = lr_product              " Range for Material
          ir_mrp_contrl = lr_mrp_contrl                " MRP Controller
          ir_mat_scope  = lr_mat_scope                " Material Scope
          ir_schling    = lr_schedul                " Scheduling
          ir_plan_mode  = lr_plan_mode                " Planning Mode
          iv_regen_plan = iv_regen_plan.              " Regenerative Planning(Checkbox)
    ENDIF.
  ENDMETHOD.



ENDCLASS.
