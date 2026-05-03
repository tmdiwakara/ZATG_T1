CLASS lhc_billingdoc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR billingdoc RESULT result.

ENDCLASS.

CLASS lhc_billingdoc IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_billing_doc_push DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_billing_doc_push IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_billing       TYPE zcl_bp_r_otc_billing_doc_push=>gty_event_info.

    IF update-billingdoc IS  NOT INITIAL.

      READ TABLE update-billingdoc ASSIGNING FIELD-SYMBOL(<lf_billingdoc>) INDEX 1.

      IF sy-subrc = 0.

        LOOP AT update-billingdoc ASSIGNING FIELD-SYMBOL(<lf_billing>).

          SELECT SINGLE precedingdocument
            FROM i_sddocumentmultilevelprocflow WITH PRIVILEGED ACCESS
          WHERE subsequentdocument = @<lf_billing>-billingdocument AND precedingdocumentcategory = 'H'
           INTO  @DATA(lv_return).

          IF sy-subrc = 0.

            SELECT SINGLE subsequentdocument
             FROM i_sddocumentmultilevelprocflow WITH PRIVILEGED ACCESS
            WHERE precedingdocument = @lv_return AND subsequentdocumentcategory = 'T' AND subsequentdocumentitem IS NOT INITIAL
             INTO  @DATA(lv_returndel).
            IF sy-subrc = 0.
              APPEND VALUE #( billingdocno   = <lf_billing>-billingdocument
                              omscode           =  <lf_billing>-omscode
                              deliveryno        =  lv_returndel ) TO lt_billing .
            ENDIF.
          ENDIF.
        ENDLOOP.

        zcl_bp_r_otc_billing_doc_push=>raise_event( it_event_info = lt_billing ).

      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_otc_billing_doc_push.
  PUBLIC SECTION.

    CLASS-METHODS on_create_event
      IMPORTING it_create_event TYPE zcl_bp_r_otc_billing_doc_push=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create_event.
    RAISE ENTITY EVENT z_r_otc_billing_doc_push~sendbillingdoc FROM it_create_event.
  ENDMETHOD.

ENDCLASS.
