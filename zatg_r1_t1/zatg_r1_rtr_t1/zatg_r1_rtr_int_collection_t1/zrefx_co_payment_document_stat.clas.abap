class ZREFX_CO_PAYMENT_DOCUMENT_STAT definition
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
  methods SEND_PYMNT_DOC_STATUS
    importing
      !OUTPUT type ZREFX_ZREFX_PAYMENT_DOCUMENT_M
    raising
      CX_AI_SYSTEM_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZREFX_CO_PAYMENT_DOCUMENT_STAT IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZREFX_CO_PAYMENT_DOCUMENT_STAT'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method SEND_PYMNT_DOC_STATUS.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'OUTPUT' kind = '0' value = ref #( OUTPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'SEND_PYMNT_DOC_STATUS'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
