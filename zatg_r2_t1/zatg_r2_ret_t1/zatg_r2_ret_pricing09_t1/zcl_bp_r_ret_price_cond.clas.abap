CLASS zcl_bp_r_ret_price_cond DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ret_price_cond.

  TYPES gty_event_info TYPE TABLE FOR EVENT z_r_ret_price_cond~condrecchange.
  CLASS-METHODS raise_event IMPORTING it_event_info TYPE gty_event_info.

ENDCLASS.

CLASS zcl_bp_r_ret_price_cond IMPLEMENTATION.

  METHOD raise_event.
    lcl_event_handler=>on_cond_event( it_cond_event = it_event_info  ).
  ENDMETHOD.

ENDCLASS.
