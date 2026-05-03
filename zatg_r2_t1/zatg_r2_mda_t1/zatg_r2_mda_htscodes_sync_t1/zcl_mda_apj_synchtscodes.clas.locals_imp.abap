CLASS lcl_destination DEFINITION CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_proxy_destination.
  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.

CLASS lcl_destination IMPLEMENTATION.

  METHOD if_proxy_destination~get_logical_port_name.

    rv_logical_port_name = zcl_atg_mdm_constants=>gc_i0061_logical_port.
  ENDMETHOD.

ENDCLASS.
