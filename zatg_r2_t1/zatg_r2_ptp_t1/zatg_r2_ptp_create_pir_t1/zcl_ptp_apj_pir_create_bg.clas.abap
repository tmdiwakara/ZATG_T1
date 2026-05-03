CLASS zcl_ptp_apj_pir_create_bg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ptp_apj_pir_create_bg IMPLEMENTATION.
  METHOD if_apj_rt_exec_object~execute.
    DATA : lr_matnr TYPE RANGE OF matnr,
           lr_werks TYPE RANGE OF werks_d.

    LOOP AT it_parameters INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN 'P_MATNR'.
*          lr_matnr = ls_parameter-low.

        WHEN 'P_WERKS'.


      ENDCASE.
    ENDLOOP.
    " call initiate method


  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters.
    et_parameter_def = VALUE #( ( selname = 'P_MATNR'
                                    kind = if_apj_dt_exec_object=>select_option
                                    datatype = 'CHAR'
                                    length = 18
                                    param_text = 'Material'
                                    changeable_ind = abap_true )

                                    ( selname = 'P_WERKS'
                                    kind = if_apj_dt_exec_object=>select_option
                                    datatype = 'CHAR'
                                    length = 4
                                    param_text = 'Plant'
                                    changeable_ind = abap_true ) ).

  ENDMETHOD.

ENDCLASS.
