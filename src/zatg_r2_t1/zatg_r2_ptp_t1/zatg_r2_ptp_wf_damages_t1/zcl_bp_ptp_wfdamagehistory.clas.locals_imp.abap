CLASS lcl_z_r_ptp_wfdamagehistory DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_ptp_wfdamagehistory IMPLEMENTATION.

  METHOD adjust_numbers.
    TYPES: BEGIN OF lty_helper_type,
             incidentid TYPE z_i_ptp_wfdamagehistory-incidentid,
             maxno      TYPE n LENGTH 6,
           END OF lty_helper_type.
    DATA: lv_max    TYPE lty_helper_type,
          lv_new_id TYPE p.
    SELECT incidentid, MAX( workflowstepnumber ) AS maxno FROM z_i_ptp_wfdamagehistory GROUP BY incidentid INTO TABLE @DATA(lt_maxitem).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT mapped-history REFERENCE INTO DATA(lv_history).
      READ TABLE lt_maxitem INTO lv_max WITH KEY incidentid = lv_history->%tmp-incidentid.

      IF sy-subrc = 0.
        lv_new_id = lv_max-maxno + 1.
      ELSE.
        lv_new_id = 1.
      ENDIF.
      lv_history->incidentid = lv_history->%tmp-incidentid.
      lv_history->workflowstepnumber = lv_new_id.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_history DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR history RESULT result.

ENDCLASS.

CLASS lhc_history IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
