CLASS lhc_wftype DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR wftype RESULT result.
    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE wftype.

ENDCLASS.

CLASS lhc_wftype IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD precheck_create.
  ENDMETHOD.

ENDCLASS.
