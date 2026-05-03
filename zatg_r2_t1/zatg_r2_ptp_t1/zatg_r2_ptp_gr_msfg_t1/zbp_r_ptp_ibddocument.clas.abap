CLASS zbp_r_ptp_ibddocument DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ptp_ibddocument.
  TYPES  gty_changed_event  TYPE TABLE FOR EVENT z_r_ptp_ibddocument~Changed.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event_changed
        IMPORTING
          it_events TYPE  gty_changed_event.
ENDCLASS.

CLASS zbp_r_ptp_ibddocument IMPLEMENTATION.
  METHOD raise_event_changed.

    lcl_event_handler=>on_changed( it_events = it_events  ).

  ENDMETHOD.
ENDCLASS.
