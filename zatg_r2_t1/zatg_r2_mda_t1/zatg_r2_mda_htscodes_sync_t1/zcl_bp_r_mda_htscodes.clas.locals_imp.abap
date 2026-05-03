CLASS lcl_z_r_mda_htscodes DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_mda_htscodes IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_htscodes DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:

      SyncInfoAction FOR MODIFY
        IMPORTING keys FOR ACTION HtsCodes~SyncInfoAction,
      get_global_authorizations FOR GLOBAL AUTHORIZATION
            IMPORTING REQUEST requested_authorizations FOR HtsCodes RESULT result.
ENDCLASS.

CLASS lhc_htscodes IMPLEMENTATION.

  METHOD SyncInfoAction.

    READ ENTITIES OF z_r_mda_htscodes IN LOCAL MODE
    ENTITY HtsCodes
    ALL FIELDS WITH
    VALUE #( FOR ls_key IN keys ( %key = ls_key-%key ) )
    RESULT data(lt_result)
    FAILED data(ls_failed)
    REPORTED data(ls_reported).

    TRY.
    " Call SOAP outbound with selected HTS codes.
        zcl_mda_apj_synchtscodes=>send_htscode( EXPORTING it_htscodes = CORRESPONDING #( lt_result ) IMPORTING es_response = DATA(ls_response) ).
      CATCH cx_ai_system_fault INTO DATA(lx_ai_system_fault).
        "handle exception
    ENDTRY.

    IF ls_response IS NOT INITIAL AND ls_response-req_in-status =  zcl_atg_mdm_constants=>gc_i0061_cpi_success_200.

      reported-htscodes =  VALUE #(  ( %msg = NEW zcl_mda_message( zcl_mda_message=>message_type-app_sync_fail )->set_vars( zcl_mda_apj_synchtscodes=>get_concat_hts_codes( it_htscodes =
CORRESPONDING #( lt_result ) ) ) )
).
    ELSE.

      failed-htscodes = VALUE #( ( %tky = keys[ 1 ]-%tky ) ).
      reported-htscodes =  VALUE #( ( %msg = NEW zcl_mda_message( zcl_mda_message=>message_type-app_sync_fail )->set_vars( zcl_mda_apj_synchtscodes=>get_concat_hts_codes( it_htscodes = CORRESPONDING #( lt_result ) ) ) ) ).
    ENDIF.

  ENDMETHOD.
  METHOD get_global_authorizations.
  data(lv_i) = 0.
  ENDMETHOD.

ENDCLASS.
