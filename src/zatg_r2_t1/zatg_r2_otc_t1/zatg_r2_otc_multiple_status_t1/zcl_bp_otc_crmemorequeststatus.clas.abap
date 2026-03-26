CLASS zcl_bp_otc_crmemorequeststatus DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_crmemorequeststatus.
  PUBLIC SECTION.
    TYPES: gty_crmemorequeststatus TYPE TABLE FOR EVENT z_r_otc_crmemorequeststatus~crmemorequeststatuschanged.

    CLASS-METHODS:
      raise_crmemoreqstatuschanged IMPORTING it_event_info TYPE gty_crmemorequeststatus.
ENDCLASS.

CLASS zcl_bp_otc_crmemorequeststatus IMPLEMENTATION.
  METHOD raise_crmemoreqstatuschanged.
    lcl_event_handler=>on_crmemorequeststatuschanged( it_event_info = it_event_info ).
  ENDMETHOD.
ENDCLASS.
