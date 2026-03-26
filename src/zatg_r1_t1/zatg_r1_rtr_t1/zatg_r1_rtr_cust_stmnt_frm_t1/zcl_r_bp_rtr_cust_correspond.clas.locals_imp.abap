CLASS lhc_z_r_rtr_cust_correspondenc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    DATA mt_data TYPE zrtrcustomerstmt_tt.
    DATA mv_total_opn_amt    TYPE fins_vfccur12.
    DATA cv_pdf_string   TYPE string.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR z_r_rtr_cust_correspondence RESULT result.

    METHODS printcustcorpdf FOR MODIFY
      IMPORTING keys FOR ACTION z_r_rtr_cust_correspondence~printcustcorpdf RESULT result.

    METHODS appl_log_read_db FOR MODIFY
      IMPORTING keys FOR ACTION z_r_rtr_cust_correspondence~appl_log_read_db RESULT result.

    METHODS display_log FOR MODIFY
      IMPORTING keys FOR ACTION z_r_rtr_cust_correspondence~display_log RESULT result.

ENDCLASS.

CLASS lhc_z_r_rtr_cust_correspondenc IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD printcustcorpdf.
    CONSTANTS: lc_total_amount TYPE bstnk VALUE 'Total Amount'.

    DATA: lt_out            TYPE STANDARD TABLE OF z_ce_rtr_cust_correspondence,
          ls_input          TYPE zrtrcustcorresp_s,
          lt_input          TYPE TABLE OF zrtrcustcorresp_s,
          lo_rapquery       TYPE REF TO if_rap_query_provider,
          lv_recipient_mail TYPE cl_bcs_mail_message=>ty_address.

    DATA(lo_printform) = NEW zcl_rtr_customer_corr_print(  ).

    lt_input = CORRESPONDING #( keys[ 1 ]-%param-formdata MAPPING account = accountnumber
                                                                  documentitem = documentitem ).

    CLEAR: ls_input.
    ls_input = lt_input[ 1 ].

    lo_printform->get_pdf( EXPORTING lt_intab = lt_input
                           IMPORTING es_pdf = DATA(lv_pdf)
                                     et_data = DATA(it_data)
                                     ev_total_opn_amt = DATA(lv_total_opn_amt)  ).

    IF keys[ 1 ]-%param-sendemail = abap_true AND ls_input-correspondence NE 'ZATG4'.
      lo_printform->send_email_rfc( EXPORTING it_data = it_data
                                              iv_total_opn_amt = lv_total_opn_amt
                                    CHANGING cv_pdf_string = lv_pdf   ).
    ENDIF.

    IF keys[ 1 ]-%param-sendemail = abap_false.
      result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( filestream = lv_pdf ) ) ) .
    ENDIF.

  ENDMETHOD.


  METHOD appl_log_read_db.

    DATA: lt_input TYPE TABLE OF zrtrcustcorresp_s,
          ls_input TYPE zrtrcustcorresp_s.

    DATA(lo_printform) = NEW zcl_rtr_customer_corr_print(  ).

    LOOP AT keys INTO DATA(ls_keys).
      ls_input = CORRESPONDING #( ls_keys ).
      ls_input-account = ls_keys-accountnumber.
      APPEND ls_input TO lt_input.
      CLEAR:ls_input, ls_keys.
    ENDLOOP.

    lo_printform->fetch_slg_logs( EXPORTING lt_intab = lt_input
                                  IMPORTING et_logs  = DATA(lt_logs) ).

    DATA(lv_lines) = lines( keys ).

    LOOP AT lt_logs INTO DATA(ls_logs).

      IF lv_lines GT 0.
        result = VALUE #( ( %cid_ref = keys[ lv_lines ]-%cid_ref
                            %param = VALUE #( messagetype   = ls_logs-msgty
                                              loghandle     = ls_logs-lognumber
                                              messagenumber = ls_logs-msgnumber
                                              messageid     = ls_logs-msgid
*                                              timestamp     = ls_logs-time_stmp
                                              msgno         = ls_logs-msgno
                                              messagevar1   = ls_logs-msgv1
                                              messagevar2   = ls_logs-msgv2
                                              messagevar3   = ls_logs-msgv3
                                              messagevar4   = ls_logs-msgv4 ) ) ).
*                                              programname   = ls_logs-userexitp ) ) ).
      ENDIF.

      lv_lines -= 1.

      CLEAR: ls_logs.
    ENDLOOP.


  ENDMETHOD.




  METHOD display_log.
    DATA: lt_input    TYPE TABLE OF zrtrcustcorresp_s,
          ls_input    TYPE zrtrcustcorresp_s,
          lt_user_ids TYPE RANGE OF  z_i_ca_user-userid.

    DATA(lo_printform) = NEW zcl_rtr_customer_corr_print(  ).

    LOOP AT keys INTO DATA(ls_keys).
      ls_input = CORRESPONDING #( ls_keys ).
      ls_input-account = ls_keys-accountnumber.
      APPEND ls_input TO lt_input.
      CLEAR:ls_input, ls_keys.
    ENDLOOP.

    lo_printform->fetch_slg_logs( EXPORTING lt_intab = lt_input
                                  IMPORTING et_logs  = DATA(lt_logs) ).

    DATA(lv_lines) = lines( keys ).
    lt_user_ids = VALUE #( FOR lv_user IN lt_logs WHERE ( aluser IS NOT INITIAL ) ( sign = 'I' option = 'EQ' low = lv_user-aluser ) ).
    DATA: lv_fullname TYPE z_i_ca_user-personfullname.

    SELECT personfullname, userid FROM z_i_ca_user WHERE userid IN @lt_user_ids INTO TABLE @DATA(lt_users).

    LOOP AT lt_logs INTO DATA(ls_logs).
      IF lv_lines GT 0.
        lv_fullname = ''.
        IF ls_logs-aluser IS NOT INITIAL.
          READ TABLE lt_users INTO DATA(ls_user)
            WITH KEY userid = ls_logs-aluser.
          IF sy-subrc = 0.
            lv_fullname = ls_user-personfullname.
          ENDIF.
        ENDIF.

        APPEND VALUE #( %tky = keys[ lv_lines ]-%tky
                        %param = VALUE #( messagetype   = ls_logs-msgty
                                          loghandle     = ls_logs-lognumber
                                          messagenumber = ls_logs-msgnumber
                                          messageid     = ls_logs-msgid
                                          msgno         = ls_logs-msgno
                                          messagevar1   = ls_logs-msgv1
                                          messagevar2   = ls_logs-msgv2
                                          messagevar3   = ls_logs-msgv3
                                          messagevar4   = ls_logs-msgv4
                                          msgout        = ls_logs-msgout
                                          logdate       = ls_logs-aldate
                                          logtime       = ls_logs-altime
                                          loguser       = ls_logs-aluser
                                          logusername = lv_fullname
                                          logusername_f = |{ lv_fullname } ({ ls_logs-aluser })| ) ) TO result.

      ELSEIF lv_lines LT 0.
        EXIT.
      ENDIF.

      lv_lines -= 1.

      CLEAR: ls_logs.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_rtr_cust_correspondenc DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_rtr_cust_correspondenc IMPLEMENTATION.

  METHOD save_modified.

    DATA(lo_printform) = NEW zcl_rtr_customer_corr_print(  ).

    lo_printform->save_slg_logs( ).

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
