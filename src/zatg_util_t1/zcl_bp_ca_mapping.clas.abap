CLASS zcl_bp_ca_mapping DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF z_i_ca_mapping_s .

  PUBLIC SECTION.
    TYPES gty_event_info TYPE TABLE FOR EVENT z_i_ca_mapping_s~syncchanges.

    CLASS-METHODS raise_event IMPORTING it_event_info TYPE gty_event_info.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_bp_ca_mapping IMPLEMENTATION.
  METHOD raise_event.
    lcl_event_handler=>on_sync_event( it_sync_event = it_event_info ).
  ENDMETHOD.
ENDCLASS.
