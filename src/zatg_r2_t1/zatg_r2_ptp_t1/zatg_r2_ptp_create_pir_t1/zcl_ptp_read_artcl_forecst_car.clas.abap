CLASS zcl_ptp_read_artcl_forecst_car DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS reading_forecast_dt
      IMPORTING
        !it_matnr          TYPE zarticle_t
        !it_plant          TYPE zwerks_t
      EXPORTING
        !et_matnr_forecast TYPE zmatnr_list_t.

    CONSTANTS gc_rtl_e0020 TYPE zca_enhid VALUE 'RTL-E0020' ##NO_TEXT.
    CONSTANTS gc_fild_source_ds4 TYPE char30 VALUE 'SOURCE_DEST' ##NO_TEXT.
    CONSTANTS gc_fild_target_car TYPE char30 VALUE 'TARGET_DEST' ##NO_TEXT.
    CONSTANTS gc_fild_zstown_plt TYPE char30 VALUE 'FILD_ZSTOWN_PLT' ##NO_TEXT.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PTP_READ_ARTCL_FORECST_CAR IMPLEMENTATION.


  METHOD reading_forecast_dt.

    DATA: lr_matnr TYPE RANGE OF matnr,
          lr_werks TYPE RANGE OF werks_d.

    "Assigning material list
    CLEAR lr_matnr.
    lr_matnr = VALUE #(
      FOR ls_matnr IN it_matnr
      ( sign = 'I' option = 'EQ' low = ls_matnr-matnr ) ).
    SORT lr_matnr.
    DELETE ADJACENT DUPLICATES FROM lr_matnr COMPARING ALL FIELDS.

    "Assigning plant
    CLEAR lr_werks.
    lr_werks = VALUE #(
      FOR ls_plant IN it_plant
      ( sign = 'I' option = 'EQ' low = ls_plant-werks ) ).
    SORT lr_werks.
    DELETE ADJACENT DUPLICATES FROM lr_werks COMPARING ALL FIELDS.


    "read material info
    SELECT matnr, werks FROM z_i_plant_mat_grp
      WHERE matnr IN @lr_matnr
        AND werks IN @lr_werks
        AND mtart IN ( 'ZERT', 'ZAWA' )
        INTO TABLE @DATA(lt_marc)
        .


    "read RFC Function module

    DATA: lt_forecast TYPE zforecast_mat_ty.

    CALL FUNCTION 'ZFM_PTP_FORECAST_DATA_RFC'
      DESTINATION 'DCACLNT300'
      EXPORTING
        it_material           = lt_marc
*      IMPORTING
*        et_forecast           = lt_forecast
      EXCEPTIONS
        system_failure        = 1
        communication_failure = 2
        OTHERS                = 3.

    IF sy-subrc = 0.
*    et_forecast = lt_forecast.
    ELSE.
      " Handle error
    ENDIF.




  ENDMETHOD.
ENDCLASS.
