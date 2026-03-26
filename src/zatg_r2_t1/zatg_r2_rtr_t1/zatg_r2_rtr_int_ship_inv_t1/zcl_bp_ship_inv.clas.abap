CLASS zcl_bp_ship_inv DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ship_inv.
TYPES gty_event_info TYPE TABLE FOR EVENT Z_R_SHIP_INV~sendShipment.

    CLASS-METHODS raise_event IMPORTING it_event_info TYPE gty_event_info.
ENDCLASS.

CLASS zcl_bp_ship_inv IMPLEMENTATION.
METHOD raise_event.
    lcl_event_handler=>on_create_event( it_create_event = it_event_info  ).
  ENDMETHOD.
ENDCLASS.
