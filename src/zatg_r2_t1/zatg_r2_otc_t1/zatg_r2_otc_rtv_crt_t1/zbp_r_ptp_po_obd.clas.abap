CLASS zbp_r_ptp_po_obd DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ptp_po_obd.
TYPES  gty_approved_event  TYPE TABLE FOR EVENT Z_R_PTP_PO_OBD~approved.

  PUBLIC SECTION.
    CLASS-METHODS:

      raise_event
        IMPORTING
          it_events TYPE  gty_approved_event.
ENDCLASS.

CLASS zbp_r_ptp_po_obd IMPLEMENTATION.
METHOD raise_event.

    lcl_event_handler=>on_approved( it_events = it_events  ).

  ENDMETHOD.
ENDCLASS.
