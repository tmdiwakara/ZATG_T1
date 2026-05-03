CLASS lhc_Z_R_MDA_JIMMY_LOG DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_mda_jimmy_log RESULT result.

ENDCLASS.

CLASS lhc_Z_R_MDA_JIMMY_LOG IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_R_MDA_JIMMY_LOG DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z_R_MDA_JIMMY_LOG IMPLEMENTATION.

  METHOD save_modified.
  data lv_temp TYPE string.
  lv_temp = 'dddd'.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
