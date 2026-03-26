CLASS zcl_bp_r_ptp_stk_matdoc DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ptp_stk_materialdoc.


  TYPES  gty_create_event  TYPE TABLE FOR EVENT z_r_ptp_stk_materialdoc~create.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event_create
        IMPORTING
          it_events TYPE  gty_create_event.

ENDCLASS.

CLASS zcl_bp_r_ptp_stk_matdoc IMPLEMENTATION.

  METHOD raise_event_create.
    lcl_event_handler=>on_create( it_events = it_events  ).
  ENDMETHOD.

ENDCLASS.
