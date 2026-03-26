CLASS lhc_purchaseorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR purchaseorder RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ purchaseorder RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK purchaseorder.

    METHODS downloadpotemplate FOR MODIFY
      IMPORTING keys FOR ACTION purchaseorder~downloadpotemplate RESULT result.
    METHODS processpoexcel FOR MODIFY
      IMPORTING keys FOR ACTION purchaseorder~processpoexcel RESULT result.


ENDCLASS.

CLASS lhc_purchaseorder IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD downloadpotemplate.
  ENDMETHOD.

  METHOD processpoexcel.
    DATA a LIKE LINE OF result.
    DATA b LIKE LINE OF a-%param-_exlrow.
    DATA c LIKE a-%param.
    result[ 1 ]-%param = c  .
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ptp_po DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_po IMPLEMENTATION.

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
