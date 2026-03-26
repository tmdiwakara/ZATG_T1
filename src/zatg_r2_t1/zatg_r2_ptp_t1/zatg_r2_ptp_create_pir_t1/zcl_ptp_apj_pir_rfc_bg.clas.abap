CLASS zcl_ptp_apj_pir_rfc_bg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ptp_apj_pir_rfc_bg IMPLEMENTATION.
  METHOD if_apj_rt_exec_object~execute.
    DATA : lt_matnr      TYPE TABLE OF zarticale_s,
           lt_werks      TYPE TABLE OF zplant_s,
           ls_matnr      TYPE zarticale_s,
           ls_werks      TYPE zplant_s,
           lt_forecast   TYPE TABLE OF zfrcst_matnr_s,
           lv_status(75) TYPE c.

    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'SO_MATNR'.
          ls_matnr =  ls_parameter-low.
          APPEND ls_matnr TO lt_matnr.
        WHEN 'SO_WERKS'.
          ls_werks =  ls_parameter-low.
          APPEND ls_werks TO lt_werks.
      ENDCASE.
    ENDLOOP.
    " call initiate method
    DATA lo_rfc TYPE REF TO zcl_ptp_read_artcl_forcst_car.
    CREATE OBJECT lo_rfc.
    CALL METHOD lo_rfc->reading_forecast_dt
      EXPORTING
        it_matnr          = lt_matnr
        it_plant          = lt_werks
      IMPORTING
        et_matnr_forecast = lt_forecast
        ev_status         = lv_status.

  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters.
    et_parameter_def = VALUE #( ( selname = 'SO_MATNR'
                                    kind = if_apj_dt_exec_object=>select_option
                                    datatype = 'CHAR'
                                    length = 18
                                    param_text = 'Material'
                                    changeable_ind = abap_true )

                                    ( selname = 'SO_WERKS'
                                    kind = if_apj_dt_exec_object=>select_option
                                    datatype = 'CHAR'
                                    length = 4
                                    param_text = 'Plant'
                                    changeable_ind = abap_true ) ).

  ENDMETHOD.

ENDCLASS.
