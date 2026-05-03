class ZRET_CO_RET_SO_GAP_OUT definition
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
  methods SEND_GAP
    importing
      !OUTPUT type ZRET_RET_SO_GAP_OUT_DT
    raising
      CX_AI_SYSTEM_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZRET_CO_RET_SO_GAP_OUT IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZRET_CO_RET_SO_GAP_OUT'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method SEND_GAP.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'OUTPUT' kind = '0' value = ref #( OUTPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'SEND_GAP'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
