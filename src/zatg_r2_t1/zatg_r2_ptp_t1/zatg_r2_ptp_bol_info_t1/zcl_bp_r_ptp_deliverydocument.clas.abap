CLASS zcl_bp_r_ptp_deliverydocument DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ptp_deliverydocument.

  TYPES  gty_createchanged_event  TYPE TABLE FOR EVENT z_r_ptp_deliverydocument~createchanged.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event_createchanged
        IMPORTING
          it_events TYPE  gty_createchanged_event.
ENDCLASS.

CLASS zcl_bp_r_ptp_deliverydocument IMPLEMENTATION.
  METHOD raise_event_createchanged.

    lcl_event_handler=>on_createchanged( it_events = it_events  ).

  ENDMETHOD.
ENDCLASS.
