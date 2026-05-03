CLASS zcl_bp_otc_deliverystatus DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_deliverystatus.
  PUBLIC SECTION.
    TYPES: gty_deliverytatus TYPE TABLE FOR EVENT z_r_otc_deliverystatus~deliverystatuschanged.

    CLASS-METHODS:
      raise_deliverystatuschanged IMPORTING it_event_info TYPE gty_deliverytatus.
ENDCLASS.

CLASS zcl_bp_otc_deliverystatus IMPLEMENTATION.
  METHOD raise_deliverystatuschanged.
    lcl_event_handler=>on_deliverystatuschanged( it_event_info = it_event_info ).
  ENDMETHOD.
ENDCLASS.
