CLASS lhc_z_r_rtr_paymnt_file DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_rtr_paymnt_file RESULT result.

ENDCLASS.

CLASS lhc_z_r_rtr_paymnt_file IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
