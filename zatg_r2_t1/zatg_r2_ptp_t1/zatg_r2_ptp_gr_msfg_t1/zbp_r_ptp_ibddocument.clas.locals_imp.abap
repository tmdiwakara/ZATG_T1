CLASS lhc_ibddocument_rbd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ibddocument_rbd RESULT result.

ENDCLASS.

CLASS lhc_ibddocument_rbd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ptp_ibddocument DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ptp_ibddocument IMPLEMENTATION.

  METHOD save_modified.
       IF update-ibddocument_rbd IS  NOT INITIAL.
      LOOP AT update-ibddocument_rbd ASSIGNING FIELD-SYMBOL(<lf_deliverydocument>).

        zbp_r_ptp_ibddocument=>raise_event_changed(
        it_events = VALUE #( (
        DeliveryDocument =  <lf_deliverydocument>-DeliveryDocument
        Status = <lf_deliverydocument>-OverallSDProcessStatus
*        Receipt_date = <lf_deliverydocument>-ReceDate
        ) ) ).

      ENDLOOP.


    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_purchaseorder.
  PUBLIC SECTION.
    CLASS-METHODS:
      on_changed
        IMPORTING
          it_events TYPE zbp_r_ptp_ibddocument=>gty_changed_event.

ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.


  METHOD on_changed.

    RAISE ENTITY EVENT z_r_ptp_ibddocument~changed FROM it_events.

  ENDMETHOD.

ENDCLASS.
