CLASS lhc_purchaseorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR purchaseorder RESULT result.

ENDCLASS.

CLASS lhc_purchaseorder IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ptp_po_sa DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ptp_po_sa IMPLEMENTATION.

  METHOD save_modified.

   IF update-purchaseorder IS  NOT INITIAL.
      LOOP AT update-purchaseorder ASSIGNING FIELD-SYMBOL(<lf_purchaseorder>).

        zcl_ptp_bp_r_po_sa=>raise_event(
        it_events = VALUE #( (
        purchaseorder =  <lf_purchaseorder>-purchaseorder
        plant = <lf_purchaseorder>-plant
        InterfaceType = <lf_purchaseorder>-InterfaceType
        purchaseordertype = <lf_purchaseorder>-purchaseordertype
            ) ) ).
      ENDLOOP.

    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_ptp_bp_r_po_sa.
  PUBLIC SECTION.
    CLASS-METHODS:

      on_approved
        IMPORTING
          it_events TYPE zcl_ptp_bp_r_po_sa=>gty_approved_event.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.
  METHOD on_approved.
    RAISE ENTITY EVENT Z_R_PTP_PO_SA~approved FROM it_events.
  ENDMETHOD.

ENDCLASS.
