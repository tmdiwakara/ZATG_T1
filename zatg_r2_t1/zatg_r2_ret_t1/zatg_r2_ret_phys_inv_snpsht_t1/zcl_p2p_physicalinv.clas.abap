CLASS zcl_p2p_physicalinv DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_p2p_physicalinv IMPLEMENTATION.
  METHOD if_rap_query_provider~select.

  TYPES: BEGIN OF ty_final,
  matnr type matnr,
  plant type werks_D,
  sloc type lgort_D,
  mat_type type mtart,
  matgrp type matkl,
    id type vbeln,
*    plant type ikpf-werks

 end of ty_final.
  data : lt_final type TABLE of ty_final.

  try.
  if Io_request->is_data_requested( ).
  data(lv_top) = io_request->get_filter( )->get_as_ranges( ).
  endif.
  catch cx_rap_query_filter_no_range.
  endtry.


  ENDMETHOD.
ENDCLASS.
