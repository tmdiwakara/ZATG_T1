CLASS lhc_occupancyhistory DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR occupancyhistory RESULT result.
    METHODS createoccupancyhistory FOR MODIFY
      IMPORTING keys FOR ACTION occupancyhistory~createoccupancyhistory.

ENDCLASS.

CLASS lhc_occupancyhistory IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD createoccupancyhistory.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_refx_occupancy_history DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_refx_occupancy_history IMPLEMENTATION.

  METHOD save_modified.

    DATA : lv_stored       TYPE abap_bool,
           lv_message_text TYPE char256.

    DATA : lt_unit_status      TYPE zbapi_re_t_occupancy_intc,
           ls_unit_status_bapi TYPE zbapi_re_occupancy_unit,
           ls_rental_object    TYPE zbapi_re_rental_object_int,
           ls_rental_object_x  TYPE zbapi_re_rental_object_intx,
           ls_response         TYPE z_a_refx_contractofferout.

    IF create-occupancyhistory[] IS NOT INITIAL.

      DATA(ls_unit_status) = create-occupancyhistory[ 1 ].

*      LOOP AT lt_unit_status ASSIGNING FIELD-SYMBOL(<lf_unit_status>).
*        IF <lf_unit_status> IS ASSIGNED.
*          APPEND INITIAL LINE TO lt_unit_status ASSIGNING <lf_unit_status>.
*          DATA(lv_objid)                 = ls_unit_status-objectid.
*          <lf_unit_status>-changeind     = 'I'.
*          <lf_unit_status>-vacinflrental = ''.
*          <lf_unit_status>-vacreason     = ls_unit_status-vacancyreason.
*          <lf_unit_status>-occfrom       = ls_unit_status-validfrom.
*          <lf_unit_status>-occto         = ls_unit_status-validto.
*          <lf_unit_status>-termnovac     = ''.
*        ENDIF.
*      ENDLOOP.

      DATA(lv_objid)                    = ls_unit_status-objectid.
      ls_unit_status_bapi-changeind     = zcl_atg_refx_constants=>gc_insert.
      ls_unit_status_bapi-vacinflrental = ''.
      ls_unit_status_bapi-vacreason     = ls_unit_status-vacancyreason.
      ls_unit_status_bapi-occfrom       = ls_unit_status-validfrom.
*      ls_unit_status_bapi-occto         = ls_unit_status-validto.
      ls_unit_status_bapi-termnovac     = ''.
      APPEND ls_unit_status_bapi TO lt_unit_status.

      ls_rental_object-validto   = ls_unit_status-validto.
      ls_rental_object_x-validto = abap_true.

      DATA(lo_obj) = NEW zcl_refx_update_unit(  ).
      lo_obj->update_unit_status(
        EXPORTING
          is_objnr              = lv_objid
          it_occupancy          = lt_unit_status
          is_rental_object      = ls_rental_object
          is_rental_object_x    = ls_rental_object_x
        IMPORTING
          ev_stored    = lv_stored
          ev_message_text = lv_message_text
      ).

*      IF lv_message_text IS INITIAL.
*        ls_response-syncstatus = 'Vacancy Reason Update-Success'.
*
*        reported-occupancyhistory =  VALUE #( (
*                                   %msg = new_message_with_text(
*                                   severity = if_abap_behv_message=>severity-success
*                                   text     = ls_response-syncstatus
*                                 ) ) ) .
*
*      ELSE.
*        ls_response-syncstatus = 'Vacancy Reason Update-Fail:'.
*        ls_response-syncfaileddetail = lv_message_text.
*        DATA(lv_message_text_display) = |{ ls_response-syncstatus } { ls_response-syncfaileddetail }|.
*
*        reported-occupancyhistory =  VALUE #( (
*                           %msg = new_message_with_text(
*                           severity = if_abap_behv_message=>severity-error
*                           text = ls_response-syncfaileddetail
*                         ) ) ) .
*      ENDIF.

    ENDIF.
  ENDMETHOD.


  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
