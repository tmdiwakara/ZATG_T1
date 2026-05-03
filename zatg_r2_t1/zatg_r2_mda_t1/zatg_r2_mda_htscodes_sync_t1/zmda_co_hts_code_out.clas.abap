class ZMDA_CO_HTS_CODE_OUT definition
  public
  inheriting from CL_PROXY_CLIENT
  create public .

public section.

  methods CONSTRUCTOR
    importing
      !DESTINATION type ref to IF_PROXY_DESTINATION optional
      !LOGICAL_PORT_NAME type PRX_LOGICAL_PORT_NAME optional
    preferred parameter LOGICAL_PORT_NAME
    raising
      CX_AI_SYSTEM_FAULT .
  methods SEND_HTS_CODE
    importing
      !OUTPUT type ZMDA_REQ_OUT
    exporting
      !INPUT type ZMDA_REQ_IN
    raising
      CX_AI_SYSTEM_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZMDA_CO_HTS_CODE_OUT IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZMDA_CO_HTS_CODE_OUT'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method SEND_HTS_CODE.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'INPUT' kind = '1' value = ref #( INPUT ) )
    ( name = 'OUTPUT' kind = '0' value = ref #( OUTPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'SEND_HTS_CODE'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
