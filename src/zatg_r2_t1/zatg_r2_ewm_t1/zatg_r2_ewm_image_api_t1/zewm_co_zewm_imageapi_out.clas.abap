class ZEWM_CO_ZEWM_IMAGEAPI_OUT definition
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
  methods SEND_IMAGE
    importing
      !OUTPUT type ZEWM_IMAGEAPI_OUT_MT
    exporting
      !INPUT type ZEWM_IMAGEAPI_OUT_RESMT
    raising
      CX_AI_SYSTEM_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZEWM_CO_ZEWM_IMAGEAPI_OUT IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZEWM_CO_ZEWM_IMAGEAPI_OUT'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method SEND_IMAGE.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'INPUT' kind = '1' value = ref #( INPUT ) )
    ( name = 'OUTPUT' kind = '0' value = ref #( OUTPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'SEND_IMAGE'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
