CLASS zcl_otc_apj_car_s4srcpty_bg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_OTC_APJ_CAR_S4SRCPTY_BG IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    DATA lo_object TYPE REF TO zcl_rtl_car_source_party_c.

    CREATE OBJECT lo_object.

    IF lo_object IS NOT INITIAL.
      CALL METHOD lo_object->get_car_details.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
