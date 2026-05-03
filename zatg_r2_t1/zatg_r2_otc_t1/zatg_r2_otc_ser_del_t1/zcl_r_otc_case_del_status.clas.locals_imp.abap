CLASS lhc_z_r_otc_case_del_status DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_case_del_status RESULT result.

    METHODS updatecaseid FOR MODIFY
      IMPORTING keys FOR ACTION z_r_otc_case_del_status~updatecaseid RESULT result.

ENDCLASS.

CLASS lhc_z_r_otc_case_del_status IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD updatecaseid.


    " Loop through each key passed in the action call
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).

      DATA(lv_delivery) = <lf_key>-%param-Deliveryno.
      DATA(lv_CaseId) = <lf_key>-%param-CaseId.

      SELECT SINGLE * FROM Z_I_OTC_FILTER_CASE_DRS  WHERE Deliveryno =  @lv_delivery  INTO @DATA(ls_delstatus).
      " Update the Z-table with the CaseID
      if sy-subrc ne 0.
      clear :ls_delstatus.
      endif.
      IF ls_delstatus IS NOT INITIAL.

        UPDATE zotcdelshipstatu
          SET case_id = @lv_caseid
          WHERE deliveryno = @lv_delivery
          and   step_counter = @ls_delstatus-MinStepCounter
          and   event_code = @ls_delstatus-EventCode.

          if sy-subrc eq 0.
          DATA(LV_FLAGE) = ABAP_TRUE.
          endif.

      ENDIF.
      " Populate result table
      result = VALUE #( BASE result ( ) ).

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_case_del_status DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_case_del_status IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
