CLASS lcl_h_ounass DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ounass RESULT result.

    METHODS addattachments FOR MODIFY
      IMPORTING keys FOR ACTION ounass~addattachments RESULT result.

    METHODS createcr FOR MODIFY
      IMPORTING keys FOR ACTION ounass~createcr RESULT result.

    METHODS getvendorid FOR MODIFY
      IMPORTING keys FOR ACTION ounass~getvendorid RESULT result.

ENDCLASS.

CLASS lcl_h_ounass IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD addattachments.
*&---------------------------------------------------------------------*
*& Method ADDATTACHMENTS                                               *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  08/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*

    TRY.
        DATA(ls_key) = VALUE #( keys[ 1 ] ).
        DATA(lv_cr)    = VALUE #( keys[ 1 ]-%param-changerequest ).


        DATA(lt_attachment) = VALUE zcl_mda_bpounass=>gtt_attachment(
                                    FOR ls_param IN ls_key-%param-itm
                                    ( VALUE #( BASE CORRESPONDING #( ls_param )
                                              changerequest = lv_cr ) )
                                    ).

        "perform add multiple attachments
        zcl_mda_bpounass=>get_instance( )->add_attachments(
          iv_cr_number  = lv_cr
          it_attachment = lt_attachment
        ).

        "update result
        MESSAGE i043(zatg_mdm) INTO DATA(lv_log).
        result = VALUE #( ( %cid = ls_key-%cid
                            %param = VALUE #( changerequest = lv_cr
                                              log           = lv_log
                                              logstatus     = CONV #('Y') )
                          ) ).

      CATCH cx_sy_itab_line_not_found.
        RETURN.

        "unexpected error occurred
      CATCH zcx_mda_msg INTO DATA(lx_msg).

        "display error message
        reported-ounass = VALUE #( ( %cid = ls_key-%cid
                                     %msg = new_message(
                                     id       = lx_msg->if_t100_message~t100key-msgid
                                     number   = lx_msg->if_t100_message~t100key-msgno
                                     severity = lx_msg->if_abap_behv_message~severity-error
                                     v1       = lx_msg->if_t100_dyn_msg~msgv1
                                     v2       = lx_msg->if_t100_dyn_msg~msgv2
                                     v3       = lx_msg->if_t100_dyn_msg~msgv3
                                     v4       = lx_msg->if_t100_dyn_msg~msgv4
                                   ) ) ).

        "set bad request
        failed-ounass = VALUE #( ( %cid = ls_key-%cid
                                   %fail-cause =  if_abap_behv=>cause-unspecific
                               ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD createcr.
*&---------------------------------------------------------------------*
*& Method CREATECR                                                     *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  08/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*

    TRY.
        DATA(ls_key) = VALUE #( keys[ 1 ] ).

        "get instance
        DATA(lo_cr) = zcl_mda_bpounass=>get_instance( ).

        "map request fields with CR create FM
        lo_cr->gs_header = CORRESPONDING #( ls_key-%param ).
        lo_cr->gt_bank   = CORRESPONDING #( ls_key-%param-bank ).

        "create change request (separate LUW)
        lo_cr->create_change_req(
          IMPORTING
            ev_cr_no  = DATA(lv_cr_no)
            et_return = DATA(lt_return)
        ).

        IF lv_cr_no IS NOT INITIAL.

          "success log message
          MESSAGE i045(zatg_mdm) INTO DATA(lv_log).
          result = VALUE #( ( %cid = ls_key-%cid
                              %param = VALUE #( changerequest = lv_cr_no
                                                log           = lv_log
                                                logstatus     = zif_mda_wrap_bp_cr_confout=>gc_mdg_cr_logstatus-cr_created
                                                VendorID      = lo_cr->gs_header-VendorID
                                                ReferenceID   = lo_cr->gs_header-ReferenceID )
                            ) ).

        ELSE.

          "error log message
          LOOP AT lt_return INTO DATA(ls_return) WHERE msgty = 'E'.

            MESSAGE ID ls_return-msgid TYPE ls_return-msgty NUMBER ls_return-msgno
            WITH ls_return-msgv1 ls_return-msgv2 ls_return-msgv3 ls_return-msgv4
            INTO DATA(lv_msg).
            lv_log = COND #( WHEN lv_log IS INITIAL
                             THEN lv_msg
                             ELSE |{ lv_log }, { lv_msg }|
                           ).
          ENDLOOP.
          result = VALUE #( ( %cid = ls_key-%cid
                              %param = VALUE #( changerequest = lv_cr_no
                                                log           = lv_log
                                                logstatus     = zif_mda_wrap_bp_cr_confout=>gc_mdg_cr_logstatus-withdrawn
                                                VendorID      = lo_cr->gs_header-VendorID
                                                ReferenceID   = lo_cr->gs_header-ReferenceID )
                            ) ).

        ENDIF.

      CATCH cx_sy_itab_line_not_found.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD getvendorid.
*&---------------------------------------------------------------------*
*& Method GETVENDORID                                                  *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  08/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*

    DATA(lv_log) = VALUE z_a_mda_bpounassout-log( ).
    DATA: lv_logstatus(2) TYPE c.

    DATA(ls_key) = VALUE #( keys[ 1 ] OPTIONAL ).

    TRY.
        zcl_mda_bpounass=>get_instance( )->get_vendorid(
          EXPORTING
            iv_vendorname  = ls_key-%param-vendorname
            iv_idno        = ls_key-%param-idno
            iv_bankname    = ls_key-%param-bankname
            iv_bankaccount = ls_key-%param-bankaccount
          IMPORTING
            ev_vendorid     = DATA(lv_vendorid)
            ev_referenceid  = DATA(lv_referenceid)
            ev_element_name = DATA(lv_element_name)
            ev_element_val  = DATA(lv_element_val)
        ).

        IF lv_vendorid IS INITIAL.
          "no duplicate found
          MESSAGE i026(zatg_mdm) INTO lv_log.
          lv_logstatus = zcl_mda_bpounass=>gc_logstatus-noduplicate.
        ELSE.
          "duplicate exist
          MESSAGE i025(zatg_mdm) WITH lv_element_name lv_element_val INTO lv_log.
          lv_logstatus = zcl_mda_bpounass=>gc_logstatus-withdrawn.
        ENDIF.

        "update result
        result = VALUE #( ( %cid = ls_key-%cid
                            %param = VALUE #( vendorid    = lv_vendorid
                                              referenceid = lv_referenceid
                                              log         = lv_log
                                              logstatus   = lv_logstatus )
                          ) ).

        "unexpected error occurred.
      CATCH zcx_mda_msg INTO DATA(lx_msg).

        "display error message
        reported-ounass = VALUE #( ( %cid = ls_key-%cid
                                     %msg = new_message(
                                     id       = lx_msg->if_t100_message~t100key-msgid
                                     number   = lx_msg->if_t100_message~t100key-msgno
                                     severity = lx_msg->if_abap_behv_message~severity-error
                                   ) ) ).

        "set bad request
        failed-ounass = VALUE #( ( %cid = ls_key-%cid
                                   %fail-cause =  if_abap_behv=>cause-unspecific
                               ) ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_s_r_mda_bpounass DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_s_r_mda_bpounass IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
