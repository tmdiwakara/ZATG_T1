CLASS lsc_z_r_mda_jimmy_choo DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_mda_jimmy_choo IMPLEMENTATION.

  METHOD save_modified.
    DATA ltv TYPE string.
    ltv = 'test'.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_Z_R_MDA_JIMMY_CHOO DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_mda_jimmy_choo RESULT result.

ENDCLASS.

CLASS lhc_Z_R_MDA_JIMMY_CHOO IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
