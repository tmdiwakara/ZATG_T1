CLASS zcl_bp_r_otc_return DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_return.
PUBLIC SECTION.
    TYPES gty_event_info TYPE TABLE FOR EVENT Z_R_OTC_RETURN~CMRCreate.

    CLASS-METHODS raise_event IMPORTING it_event_info TYPE gty_event_info.
ENDCLASS.

CLASS zcl_bp_r_otc_return IMPLEMENTATION.
METHOD raise_event.
    lcl_event_handler=>on_create_event( it_create_event = it_event_info  ).
  ENDMETHOD.
ENDCLASS.
