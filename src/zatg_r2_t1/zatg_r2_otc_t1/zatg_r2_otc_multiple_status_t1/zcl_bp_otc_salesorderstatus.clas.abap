CLASS zcl_bp_otc_salesorderstatus DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_salesorderstatus.
  PUBLIC SECTION.
    TYPES: gty_salesorderstatus TYPE TABLE FOR EVENT z_r_otc_salesorderstatus~salesorderstatuschanged.

    CLASS-METHODS:
      raise_salesorderstatuschanged IMPORTING it_event_info TYPE gty_salesorderstatus.
ENDCLASS.

CLASS zcl_bp_otc_salesorderstatus IMPLEMENTATION.
  METHOD raise_salesorderstatuschanged.
    lcl_event_handler=>on_salesorderstatuschanged( it_event_info = it_event_info ).
  ENDMETHOD.
ENDCLASS.
