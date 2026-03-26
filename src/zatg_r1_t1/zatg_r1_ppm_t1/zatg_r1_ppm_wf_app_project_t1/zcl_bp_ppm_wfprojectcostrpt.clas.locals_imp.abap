CLASS lhc_costrpt DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR costrpt RESULT result.
    METHODS sendapprovalresultemail FOR DETERMINE ON MODIFY
      IMPORTING keys FOR costrpt~sendapprovalresultemail.
    METHODS journalentrypost FOR MODIFY
      IMPORTING keys FOR ACTION costrpt~journalentrypost.
ENDCLASS.

CLASS lhc_costrpt IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD sendapprovalresultemail.
    READ ENTITIES OF z_r_ppm_wfprojectcostrpt IN LOCAL MODE
    ENTITY costrpt
    FIELDS ( reportstatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(changedreports).

    LOOP AT changedreports ASSIGNING FIELD-SYMBOL(<lf_report>).
      zcl_ppm_wfprojectcostrpt=>send_approval_email( iv_report = <lf_report>-%data ).
    ENDLOOP.

  ENDMETHOD.


  METHOD journalentrypost.
    DATA: it_return_msg   TYPE zmsginfo_tt,
          lv_severity     TYPE if_abap_behv_message=>t_severity,
          lv_journalentry TYPE i_journalentrytp.

    READ ENTITIES OF z_r_ppm_wfprojectcostrpt IN LOCAL MODE
    ENTITY costrpt
    FIELDS ( reportstatus companycode reportnumber transactioncurrency forecastfinalvalue_cm debitglaccount creditglaccount projectnumber ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result_data).

    LOOP AT lt_result_data ASSIGNING FIELD-SYMBOL(<lf_result_data>).
      zcl_ppm_wfprojectcostrpt=>jepost(
          EXPORTING ev_report_info = <lf_result_data>-%data
        IMPORTING
        lv_journalentry = lv_journalentry
          et_return_msg = it_return_msg
      ).

      IF it_return_msg IS NOT INITIAL.
        LOOP AT it_return_msg ASSIGNING FIELD-SYMBOL(<lf_msg>).
          IF <lf_msg>-severity = 'E'.
            lv_severity = if_abap_behv_message=>severity-error.
          ENDIF.

          APPEND VALUE #( %tky = keys[ 1 ]-%tky
                          %msg = new_message_with_text(
                                   severity = lv_severity
                                   text     = CONV string( <lf_msg>-text )
                                 ) ) TO reported-costrpt.
        ENDLOOP.
      ENDIF.

      IF lv_journalentry IS NOT INITIAL AND lv_journalentry-accountingdocument IS NOT INITIAL .
        ##EML_IN_LOOP_OK
        MODIFY ENTITIES OF z_r_ppm_wfprojectcostrpt IN LOCAL MODE
        ENTITY costrpt
        UPDATE FIELDS ( reportstatus financedocumentnumber )
        WITH VALUE #( (   %key = <lf_result_data>-%key
                          reportstatus = '07'
                          financedocumentnumber = lv_journalentry-accountingdocument ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ppm_wfprojectcostrpt DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ppm_wfprojectcostrpt IMPLEMENTATION.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
