CLASS zcl_refx_update_unit_status_t1 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_REFX_UPDATE_UNIT_STATUS_T1 IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA : lv_objnr           TYPE recaobjnr,
           lv_stored          TYPE recabool,
           lv_message_text    TYPE char256,
           lt_occupancy       TYPE TABLE OF zrefx_bapi_re_occupancy_intc,
           ls_rental_object   TYPE zbapi_re_rental_object_int,
           ls_rental_object_x TYPE zbapi_re_rental_object_intx.


    zcl_refx_update_unit_factory=>create_instance( )->update_unit_status(
       EXPORTING
         it_objnr             = lv_objnr
         it_occupancy         = lt_occupancy
         is_rental_object     = ls_rental_object
         is_rental_object_x   = ls_rental_object_x
       IMPORTING
         ev_stored            = lv_stored
         ev_message_text      = lv_message_text
     ).

  ENDMETHOD.
ENDCLASS.
