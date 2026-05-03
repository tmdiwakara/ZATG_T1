*------------------------------------------------------------------------
* Spec ID          : PTP-OB-I0007
* Author           : AsiriM - Rizing
* Func owner       : Roger H
* Date             : 04-07-2025
* TR Number        : DS4K902372
* Description      : Behavior Definition class . raise event
*------------------------------------------------------------------------


CLASS zcl_bp_r_purchaseorder DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_purchaseorder.

  TYPES  gty_approved_event  TYPE TABLE FOR EVENT z_r_purchaseorder~approved.
  TYPES  gty_createchanged_event  TYPE TABLE FOR EVENT z_r_purchaseorder~createchanged.
  TYPES  gty_createchangedsto_event  TYPE TABLE FOR EVENT z_r_purchaseorder~createchangedsto.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event_createchangedsto
        IMPORTING
          it_events TYPE  gty_createchangedsto_event,

      raise_event_createchanged
        IMPORTING
          it_events TYPE  gty_createchanged_event,

      raise_event
        IMPORTING
          it_events TYPE  gty_approved_event.

ENDCLASS.

CLASS zcl_bp_r_purchaseorder IMPLEMENTATION.

  METHOD raise_event.

    lcl_event_handler=>on_approved( it_events = it_events  ).

  ENDMETHOD.

  METHOD raise_event_createchanged.

    lcl_event_handler=>on_createchanged( it_events = it_events  ).

  ENDMETHOD.

  METHOD raise_event_createchangedsto.

    lcl_event_handler=>on_createchangedsto( it_events = it_events  ).

  ENDMETHOD.

ENDCLASS.
