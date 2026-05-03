CLASS lsc_z_r_ptp_sfadailybal DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.


ENDCLASS.

CLASS lsc_z_r_ptp_sfadailybal IMPLEMENTATION.

  METHOD save_modified.

  ENDMETHOD.
  METHOD cleanup_finalize.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_sfadailybal DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR sfadailybal RESULT result.
    METHODS startprocessing FOR MODIFY
      IMPORTING keys FOR ACTION sfadailybal~startprocessing.

ENDCLASS.

CLASS lhc_sfadailybal IMPLEMENTATION.

  METHOD get_instance_authorizations.

  ENDMETHOD.

  METHOD StartProcessing.
   DATA(lo_daily_stock) = NEW zcl_ptp_sfa_daily__stock( ).
   lo_daily_stock->process( ).
  ENDMETHOD.

ENDCLASS.
