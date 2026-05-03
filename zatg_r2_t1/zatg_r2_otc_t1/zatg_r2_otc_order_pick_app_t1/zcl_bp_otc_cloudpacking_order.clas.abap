CLASS zcl_bp_otc_cloudpacking_order DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_cloudpacking_ecomorder.
  PUBLIC SECTION.
    TYPES: gty_order TYPE TABLE FOR EVENT z_r_otc_cloudpacking_ecomorder~orderchanged.

    CLASS-METHODS:
      raise_orderchanged IMPORTING it_event_info TYPE gty_order.
ENDCLASS.

CLASS zcl_bp_otc_cloudpacking_order IMPLEMENTATION.
  METHOD raise_orderchanged.
    lcl_event_handler=>on_orderchanged( it_event_info = it_event_info ).
  ENDMETHOD.
ENDCLASS.
