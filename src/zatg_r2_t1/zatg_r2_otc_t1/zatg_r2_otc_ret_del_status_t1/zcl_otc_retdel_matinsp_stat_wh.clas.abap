class ZCL_OTC_RETDEL_MATINSP_STAT_WH definition
  public
  final
  create public .

public section.

  class-methods GET_INSTANCE
    returning
      value(RO_INSTANCE) type ref to ZCL_OTC_RETDEL_MATINSP_STAT_WH .
  methods SET_RETDEL_MATINSP_WH
    importing
      !IV_MATINSP_WH type ABAP_BOOLEAN .
  methods GET_RETDEL_MATINSP_WH
    exporting
      !EV_MATINSP_WH type ABAP_BOOLEAN .
protected section.
private section.

  class-data GO_INSTANCE type ref to ZCL_OTC_RETDEL_MATINSP_STAT_WH .
  data GV_MATINSP_WH type ABAP_BOOLEAN .
ENDCLASS.



CLASS ZCL_OTC_RETDEL_MATINSP_STAT_WH IMPLEMENTATION.


  method get_instance.
*&---------------------------------------------------------------------------*
*Return Delivery Material Inspection Status WH                               *
*&---------------------------------------------------------------------------*
*& Title        :  Confirm Return Del Status to Dubai Custom R               *
*& Item Ref     :  OTC-OB-I0022                                              *
*& Date         :  22/10/2025                                                *
*& Author       :  Deepthi G/TM6701                                          *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer   Request #            Description                *
*&---------------------------------------------------------------------------*
*& 22/10/2025   Deepthi G    DS4K903109           Initial Development        *
*&---------------------------------------------------------------------------*
    IF go_instance IS NOT BOUND.
      go_instance = NEW zcl_otc_retdel_matinsp_stat_wh( ).
    ENDIF.
    ro_instance = go_instance.
  endmethod.


  method get_retdel_matinsp_wh.
*&---------------------------------------------------------------------------*
*Return Delivery Material Inspection Status WH                               *
*&---------------------------------------------------------------------------*
*& Title        :  Confirm Return Del Status to Dubai Custom R               *
*& Item Ref     :  OTC-OB-I0022                                              *
*& Date         :  22/10/2025                                                *
*& Author       :  Deepthi G/TM6701                                          *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer   Request #            Description                *
*&---------------------------------------------------------------------------*
*& 22/10/2025   Deepthi G    DS4K903109           Initial Development        *
*&---------------------------------------------------------------------------*
    "Get the material inspection flag
    ev_matinsp_wh = gv_matinsp_wh.
  endmethod.


  method set_retdel_matinsp_wh.
*&---------------------------------------------------------------------------*
*Return Delivery Material Inspection Status WH                               *
*&---------------------------------------------------------------------------*
*& Title        :  Confirm Return Del Status to Dubai Custom R               *
*& Item Ref     :  OTC-OB-I0022                                              *
*& Date         :  22/10/2025                                                *
*& Author       :  Deepthi G/TM6701                                          *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer   Request #            Description                *
*&---------------------------------------------------------------------------*
*& 22/10/2025   Deepthi G    DS4K903109           Initial Development        *
*&---------------------------------------------------------------------------*
    "Store the material inspection flag
    gv_matinsp_wh = iv_matinsp_wh.
  endmethod.
ENDCLASS.
