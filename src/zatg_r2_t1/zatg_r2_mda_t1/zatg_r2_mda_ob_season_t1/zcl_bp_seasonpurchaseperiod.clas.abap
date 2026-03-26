CLASS zcl_bp_seasonpurchaseperiod DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_mda_seasonpurchaseperiod.

  TYPES  gty_created_event  TYPE TABLE FOR EVENT z_r_mda_seasonpurchaseperiod~created.
  TYPES  gty_changed_event  TYPE TABLE FOR EVENT z_r_mda_seasonpurchaseperiod~changed.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event
        IMPORTING
          it_events TYPE  gty_created_event.

ENDCLASS.



CLASS ZCL_BP_SEASONPURCHASEPERIOD IMPLEMENTATION.


  METHOD raise_event.

*    lcl_event_handler=>on_approved( it_events = it_events  ).

  ENDMETHOD.
ENDCLASS.
