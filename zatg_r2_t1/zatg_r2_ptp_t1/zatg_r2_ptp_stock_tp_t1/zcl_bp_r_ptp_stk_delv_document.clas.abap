CLASS zcl_bp_r_ptp_stk_delv_document DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF Z_R_PTP_STK_DELV_DOCUMENT.

    TYPES  gty_createchanged_event  TYPE TABLE FOR EVENT Z_R_PTP_STK_DELV_DOCUMENT~CreateChanged.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event_createchanged
        IMPORTING
          it_events TYPE  gty_createchanged_event.

ENDCLASS.



CLASS zcl_bp_r_ptp_stk_delv_document IMPLEMENTATION.

  METHOD raise_event_createchanged.
    lcl_event_handler=>on_createchanged( it_events = it_events  ).
  ENDMETHOD.

ENDCLASS.
