CLASS zcl_refx_pymnt_status DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES : gtt_templ_val TYPE if_apj_rt_exec_object=>tt_templ_val.

    CLASS-METHODS get_instance
      RETURNING VALUE(ro_instance) TYPE REF TO zcl_refx_pymnt_status.

    METHODS get_application_job_info
      IMPORTING it_sel_data TYPE gtt_templ_val.

    METHODS call_soap_service.

    CLASS-DATA gr_instance TYPE REF TO zcl_refx_pymnt_status.
    DATA : gt_sel_data TYPE gtt_templ_val.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_REFX_PYMNT_STATUS IMPLEMENTATION.


  METHOD get_instance.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : REFX_RE-OB-I0013                                                *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Hiren Kalsariya-Rizing                                          *&
*& Date             : 18/06/2025                                                      *&
*& Description      : Custom class for send Payment document status to sales force    *&
*&                                                                                    *&
*&------------------------------------------------------------------------------------*&

    IF  gr_instance IS NOT BOUND.
      gr_instance = NEW zcl_refx_pymnt_status( ).
    ENDIF.

    ro_instance = gr_instance.

  ENDMETHOD.


  METHOD get_application_job_info.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : REFX_RE-OB-I0013                                                *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Hiren Kalsariya-Rizing                                          *&
*& Date             : 18/06/2025                                                      *&
*& Description      : Custom class for send Payment document status to sales force    *&
*&                                                                                    *&
*&------------------------------------------------------------------------------------*&

    " Assign application job selection screen values
    IF it_sel_data[] IS NOT INITIAL.
      gt_sel_data[] = it_sel_data[].
    ENDIF.

    me->call_soap_service( ).

  ENDMETHOD.


  METHOD call_soap_service.

*&------------------------------------------------------------------------------------*&
*& WRICEF Object    : REFX_RE-OB-I0013                                                *&
*& Program Name     : -                                                               *&
*& Author           : Kasun Lasantha- Rizing                                          *&
*& Func owner       : Hiren Kalsariya-Rizing                                          *&
*& Date             : 18/06/2025                                                      *&
*& Description      : Custom class for send Payment document status to sales force    *&
*&                                                                                    *&
*&------------------------------------------------------------------------------------*&

    TYPES : BEGIN OF lty_comp_date,
              bukrs TYPE bukrs,
              budat TYPE budat,
            END OF lty_comp_date.


    TYPES: BEGIN OF lty_range_bukrs,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE bukrs,
             high   TYPE bukrs,
           END OF lty_range_bukrs.

    TYPES: BEGIN OF lty_range_budat,
             sign   TYPE c LENGTH 1,
             option TYPE c LENGTH 2,
             low    TYPE budat,
             high   TYPE budat,
           END OF lty_range_budat.


    DATA : lt_comp_date TYPE TABLE OF lty_comp_date,
           lt_bukrs     TYPE TABLE OF lty_range_bukrs,
           lt_budat     TYPE TABLE OF lty_range_budat.

    DATA : ls_pay_doc_sta TYPE zrefx_zrefx_payment_document_i,
           lt_pay_doc_sta TYPE zrefx_zrefx_payment_document_m.

    DATA : lo_proxy     TYPE REF TO zrefx_co_payment_document_stat,
           lo_exception TYPE REF TO cx_ai_system_fault.

    DATA : lv_exception_msg TYPE string,
           lv_date_low      TYPE zd_gdatu,
           lv_date_high     TYPE zd_gdatu,
           lv_gjahr         TYPE gjahr.


    IF gt_sel_data[] IS NOT INITIAL.
      LOOP AT gt_sel_data ASSIGNING FIELD-SYMBOL(<lf_sel_data>).

        CASE <lf_sel_data>-selname.

          WHEN zcl_atg_refx_constants=>gc_apj_sel_param_comp.

            APPEND INITIAL LINE TO lt_bukrs ASSIGNING FIELD-SYMBOL(<lf_bukrs>).
            <lf_bukrs>-sign = 'I'.
            <lf_bukrs>-option = 'EQ'.
            <lf_bukrs>-low = <lf_sel_data>-low.
            <lf_bukrs>-high = <lf_sel_data>-high.

*          WHEN zcl_atg_refx_constants=>gc_apj_sel_param_date.
*
*            APPEND INITIAL LINE TO lt_budat ASSIGNING FIELD-SYMBOL(<lf_budat>).
*
*            <lf_budat>-sign = 'I'.
*            <lf_budat>-option = 'EQ'.
*            <lf_budat>-low = <lf_sel_data>-low.
*            <lf_budat>-high = <lf_sel_data>-high.

        ENDCASE.
      ENDLOOP.
    ENDIF.

    APPEND INITIAL LINE TO lt_budat ASSIGNING FIELD-SYMBOL(<lf_budat>).
    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
    lv_gjahr = lv_date+0(4).

    <lf_budat>-sign = 'I'.
    <lf_budat>-option = 'EQ'.
    <lf_budat>-low = lv_date - 1.
    <lf_budat>-high = <lf_sel_data>-high.

    SELECT bsad~bukrs,
           bsad~belnr,
           bsad~kunnr,
           bsad~augbl,
           bsad~augdt,
           bsad~dmbtr,
           bsad~budat,
           bsad~gjahr,
           bsad~xragl,
           bsad~buzei
    FROM  z_i_refx_bkpf_bsad_ddl AS bsad
    WHERE bsad~bukrs IN @lt_bukrs
    AND bsad~budat IN @lt_budat
    AND bsad~gjahr = @lv_gjahr
    AND bsad~augbl IS NOT INITIAL
    AND bsad~augdt IS NOT INITIAL
    INTO TABLE @DATA(lt_bsad).


    IF sy-subrc = 0.
      SELECT bkpf~belnr,
             bkpf~bukrs,
             bkpf~gjahr,
             bkpf~xreversal
      FROM z_i_refx_bkpf AS bkpf
      INNER JOIN @lt_bsad AS bsad
      ON bkpf~belnr = bsad~belnr
      WHERE bkpf~bukrs IN @lt_bukrs
      INTO TABLE @DATA(lt_bkpf).

      IF sy-subrc = 0.
        DATA(lv_bkpf_ok) = abap_true.
      ENDIF.
    ENDIF.


    LOOP AT lt_bsad ASSIGNING FIELD-SYMBOL(<lf_bsad>).

      IF lv_bkpf_ok = abap_true.
        TRY.
            DATA(ls_payment_status) = lt_bkpf[ belnr = <lf_bsad>-belnr ].
            IF ls_payment_status-xreversal IS INITIAL.
              ls_pay_doc_sta-payment_status = 'Y'.
              ls_pay_doc_sta-company_code = <lf_bsad>-bukrs.
              ls_pay_doc_sta-customer = <lf_bsad>-kunnr.
              ls_pay_doc_sta-clearing_doc_no = <lf_bsad>-belnr.
              ls_pay_doc_sta-clearing_date = <lf_bsad>-augdt.
              ls_pay_doc_sta-amount_local_curr = <lf_bsad>-dmbtr.
              ls_pay_doc_sta-posting_date = <lf_bsad>-budat.
              APPEND ls_pay_doc_sta TO lt_pay_doc_sta-zrefx_payment_document_mt-invoice_details.
              CLEAR : ls_pay_doc_sta.
*            ELSE.
*              ls_pay_doc_sta-payment_status = ''.
            ENDIF.
          CATCH cx_sy_itab_line_not_found INTO DATA(lx_line_not_found).

        ENDTRY.

      ENDIF.

    ENDLOOP.


    TRY.
        CREATE OBJECT lo_proxy.
        CALL METHOD lo_proxy->send_pymnt_doc_status
          EXPORTING
            output = lt_pay_doc_sta.
        COMMIT WORK.
      CATCH cx_ai_system_fault INTO lo_exception.
*        lv_exception_msg = lo_exception->errortext.
**        MESSAGE lv_exception_msg TYPE 'E'.
        EXIT.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
