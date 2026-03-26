FUNCTION zfm_costrptjepost.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(EV_REPORT_INFO) TYPE  Z_R_PPM_WFPROJECTCOSTRPT
*"  EXPORTING
*"     VALUE(ET_RETURN_MSG) TYPE  ZMSGINFO_TT
*"     VALUE(EV_JOURNALENTRY) TYPE  I_JOURNALENTRYTP
*"----------------------------------------------------------------------
  DATA: lt_je_deep     TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post,
        lv_cid         TYPE abp_behv_cid,
        ls_failed_deep TYPE RESPONSE FOR FAILED i_journalentrytp,
        lv_msg_text    TYPE string,
        lv_msg_type    TYPE zchar01.

  TRY.
      lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
    CATCH cx_uuid_error.
      ASSERT 1 = 0.
  ENDTRY.

  DATA(lv_sy_date) = cl_abap_context_info=>get_system_date( ).
  DATA(lv_debit) = |{ ev_report_info-forecastfinalvalue_cm }|.
  DATA(lv_credit) = |-{ ev_report_info-forecastfinalvalue_cm }|.

  APPEND INITIAL LINE TO lt_je_deep ASSIGNING FIELD-SYMBOL(<je_deep>).
  <je_deep>-%cid = lv_cid.
  <je_deep>-%param = VALUE #(
    "ReferenceDocumentType = gc_ppm_w0004_documenttype
    businesstransactiontype = zcl_atg_ppm_constants=>gc_ppm_w0004_bustrantype
    accountingdocumenttype = zcl_atg_ppm_constants=>gc_ppm_w0004_accdocumenttype
    documentreferenceid = ev_report_info-reportnumber "'REPORT NUMBER'
    createdbyuser = sy-uname
    companycode = ev_report_info-companycode
    documentdate = lv_sy_date
    postingdate = lv_sy_date
    accountingdocumentheadertext = 'COST REPORT APPROVAL -  JE POSTING'

    _glitems = VALUE #(
        (
            "Item 1 (Debit Entry)

            glaccountlineitem = |001|
            glaccount = ev_report_info-debitglaccount
            documentitemtext = TEXT-001 " 'Debit Entry'
            taxcode = 'V0'
            wbselement = ev_report_info-projectnumber
            _currencyamount = VALUE #(
                (
                    currencyrole = '00'
                    journalentryitemamount = lv_debit
                    currency = ev_report_info-transactioncurrency
                )
            )
        )
        (
            " Item 2 (Credit Entry)

            glaccountlineitem = |002|
            glaccount = ev_report_info-creditglaccount
            documentitemtext = TEXT-000 " 'Credit Entry'
            taxcode = 'V0'
            "costcenter = '1050200010'
            wbselement = ev_report_info-projectnumber
            _currencyamount = VALUE #(
                (
                    currencyrole = '00'
                    journalentryitemamount = lv_credit
                    currency = ev_report_info-transactioncurrency
                )
            )
        )
    )
  ).

  MODIFY ENTITIES OF i_journalentrytp PRIVILEGED
  ENTITY journalentry
  EXECUTE post FROM lt_je_deep
  FAILED ls_failed_deep
  REPORTED DATA(ls_reported_deep)
  MAPPED DATA(ls_mapped_deep).

  IF ls_failed_deep IS NOT INITIAL.
    LOOP AT ls_reported_deep-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
      lv_msg_text = <ls_reported_deep>-%msg->if_message~get_text( ).
      lv_msg_type = <ls_reported_deep>-%msg->m_severity.

      APPEND VALUE #( severity = lv_msg_type text = lv_msg_text ) TO et_return_msg.
    ENDLOOP.
  ELSE.
    COMMIT ENTITIES BEGIN
    RESPONSE OF i_journalentrytp
    FAILED DATA(lt_commit_failed)
    REPORTED DATA(lt_commit_reported).

    IF sy-subrc = 0.
    ENDIF.

    COMMIT ENTITIES END.

    IF sy-subrc = 0 AND lt_commit_reported IS NOT INITIAL.
      LOOP AT lt_commit_reported-journalentry ASSIGNING FIELD-SYMBOL(<ls_commit_repo>).
        lv_msg_text = <ls_commit_repo>-%msg->if_message~get_text( ).
        lv_msg_type = <ls_commit_repo>-%msg->m_severity.

        APPEND VALUE #( severity = lv_msg_type text = lv_msg_text ) TO et_return_msg.

        ev_journalentry = CORRESPONDING #( <ls_commit_repo>-%key ).
      ENDLOOP.
    ENDIF.
  ENDIF.


ENDFUNCTION.
