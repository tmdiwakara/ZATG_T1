CLASS lhc_zrtl_ir_pp_mass_exl DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zrtl_ir_pp_mass_exl RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zrtl_ir_pp_mass_exl.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zrtl_ir_pp_mass_exl.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zrtl_ir_pp_mass_exl.

    METHODS read FOR READ
      IMPORTING keys FOR READ zrtl_ir_pp_mass_exl RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zrtl_ir_pp_mass_exl.

ENDCLASS.

CLASS lhc_zrtl_ir_pp_mass_exl IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zrtl_ir_pp_mass_exl DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zrtl_ir_pp_mass_exl IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
