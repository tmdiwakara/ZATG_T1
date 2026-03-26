CLASS zcl_bp_otc_inspection_det DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_inspection_det.
  PUBLIC SECTION.
    TYPES: gty_inspection_data TYPE TABLE FOR EVENT z_r_otc_inspection_det~retinspectiondata.
    CLASS-METHODS: raise_event IMPORTING it_event_info TYPE gty_inspection_data.
ENDCLASS.

CLASS zcl_bp_otc_inspection_det IMPLEMENTATION.
  METHOD raise_event.
    lcl_event_handler=>on_retinspectiondata( it_event_info = it_event_info ).
  ENDMETHOD.
ENDCLASS.
