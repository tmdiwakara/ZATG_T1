CLASS zcl_bp_otc_creditmemostatus DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_creditmemostatus.
  PUBLIC SECTION.
    TYPES: gty_creditmemostatus TYPE TABLE FOR EVENT z_r_otc_creditmemostatus~creditmemostatuschanged.

    CLASS-METHODS:
      raise_creditmemostatuschanged IMPORTING it_event_info TYPE gty_creditmemostatus.
ENDCLASS.

CLASS zcl_bp_otc_creditmemostatus IMPLEMENTATION.
  METHOD raise_creditmemostatuschanged.
    lcl_event_handler=>on_creditmemostatuschanged( it_event_info = it_event_info ).
  ENDMETHOD.
ENDCLASS.
