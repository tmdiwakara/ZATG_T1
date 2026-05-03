CLASS lhc_z_r_ptp_damagewfdelegateus DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_ptp_damagewfdelegateuser RESULT result.

ENDCLASS.

CLASS lhc_z_r_ptp_damagewfdelegateus IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
