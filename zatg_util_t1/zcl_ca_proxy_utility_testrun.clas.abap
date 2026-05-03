*&-------------------------------------------------------------------------------*
*& Enhancement: Proxy Utility.               *
*&-------------------------------------------------------------------------------*
*& Title        :  Proxy Utility Methods - Test
*& Item Ref     :  ABAP Utility
*& Date         :  07-Mar-2025
*& Author       :  Thushara Samaradiwakara / TM6389
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 07-Mar-2025  TM6389        DS4K900586    DEV:ABAP-Utility Classses
*&-------------------------------------------------------------------------------*

CLASS zcl_ca_proxy_utility_testrun DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    DATA: gs_srv_info TYPE zca_proxyinfo_s.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS:    read IMPORTING iv_out TYPE REF TO if_oo_adt_classrun_out,
      create IMPORTING iv_out TYPE REF TO if_oo_adt_classrun_out,
      action IMPORTING iv_out TYPE REF TO if_oo_adt_classrun_out .
ENDCLASS.



CLASS zcl_ca_proxy_utility_testrun IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
*    me->action( iv_out = out ).
    me->create( iv_out = out ).
    me->read( iv_out = out ).
  ENDMETHOD.

  METHOD action.
    DATA: ls_object_key TYPE z_r_otc_outbdelivery.
    gs_srv_info = VALUE #(
            service_id = 'Z_UI_OTC_OUTBDELIVERY'
            service_version = '0001'
            repository_id = 'SRVD'
            target_entity = 'OUTBDELIVERIES'
            odata_ver = 'V4'
            action_name = ''
     ).
    zcl_ca_proxy_utility=>request_for_action( EXPORTING is_srv_info = gs_srv_info
                                                        iv_object_key = ls_object_key ).

  ENDMETHOD.
  ##NEEDED
  METHOD create.
    gs_srv_info = VALUE #(
            service_id = 'Z_UI_OTC_OUTBDELIVERY'
            service_version = '0001'
            repository_id = 'SRVD'
            target_entity = 'OUTBDELIVERIES'
            odata_ver = 'V4'
            action_name = ''
     ).

  ENDMETHOD.

  ##NEEDED
  METHOD read.
  ENDMETHOD.

ENDCLASS.
