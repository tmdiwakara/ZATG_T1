CLASS lhc_Z_I_OTC_SOURCELISTMATNRPAR DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_i_otc_sourcelistmatnrparam RESULT result.

    METHODS LoadExcelContent FOR MODIFY
      IMPORTING keys FOR ACTION z_i_otc_sourcelistmatnrparam~LoadExcelContent RESULT result.

ENDCLASS.

CLASS lhc_Z_I_OTC_SOURCELISTMATNRPAR IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD LoadExcelContent.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_I_OTC_SOURCELISTMATNRPAR DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z_I_OTC_SOURCELISTMATNRPAR IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
