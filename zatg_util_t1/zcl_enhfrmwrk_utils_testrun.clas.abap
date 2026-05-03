*&-------------------------------------------------------------------------------*
*& Enhancement: Enhancement Framework Utility.               *
*&-------------------------------------------------------------------------------*
*& Title        :  Enhancement Framework Utility - Test
*& Item Ref     :  ABAP Utility
*& Date         :  04-Apr-2025
*& Author       :  Thushara Samaradiwakara / TM6389
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 04-Apr-2025  TM6389        DS4K900583    DEV:ABAP-Enhancement Framework
*&-------------------------------------------------------------------------------*
CLASS zcl_enhfrmwrk_utils_testrun DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_enhfrmwrk_utils_testrun IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lv_enh_active_building) =  zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = 'REFX-RE-OB-I0003-001' ).
    out->write(
      EXPORTING
        data   = lv_enh_active_building
        name   = 'REFX-RE-OB-I0003-001'
    ).

    DATA(lv_enh_active_ro) =  zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = 'REFX-RE-OB-I0003-002' ).
    out->write(
  EXPORTING
    data   = lv_enh_active_building
    name   = 'REFX-RE-OB-I0003-002'
).
  ENDMETHOD.

ENDCLASS.
