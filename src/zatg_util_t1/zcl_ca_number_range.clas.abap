CLASS zcl_ca_number_range DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS create_number_range_object
      IMPORTING
        iv_object      TYPE cl_numberrange_objects=>nr_attributes-object
        !iv_domlen     TYPE cl_numberrange_objects=>nr_attributes-domlen
        !iv_percent    TYPE cl_numberrange_objects=>nr_attributes-percentage
        !iv_package    TYPE cl_numberrange_objects=>nr_attributes-devclass
        !iv_transport  TYPE cl_numberrange_objects=>nr_attributes-corrnr
        !iv_txtshort   TYPE cl_numberrange_objects=>nr_obj_text-txtshort
        !iv_txt        TYPE cl_numberrange_objects=>nr_obj_text-txt
      EXPORTING
        !ev_object     TYPE cl_numberrange_objects=>nr_attributes-object
        !ev_status     TYPE c
        !ev_error_text TYPE string.

    METHODS create_number_range
      IMPORTING
        !iv_range_nr    TYPE cl_numberrange_intervals=>nr_nriv_line-nrrangenr
        !iv_from        TYPE cl_numberrange_intervals=>nr_nriv_line-fromnumber
        !iv_to          TYPE cl_numberrange_intervals=>nr_nriv_line-tonumber
        !iv_process_ind TYPE cl_numberrange_intervals=>nr_nriv_line-procind
        !iv_object      TYPE cl_numberrange_intervals=>nr_object
      EXPORTING
        !ev_status      TYPE c
        !ev_error_text  TYPE string.

    METHODS draw_number
      IMPORTING
        iv_range_nr   TYPE cl_numberrange_runtime=>nr_interval
        iv_object     TYPE cl_numberrange_runtime=>nr_object
      EXPORTING
        ev_number     TYPE zchar20
        ev_error_text TYPE string
        ev_status     TYPE c.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ca_number_range IMPLEMENTATION.
  METHOD create_number_range.
    TRY.
        cl_numberrange_intervals=>create(
          EXPORTING interval  = VALUE #( ( nrrangenr = iv_range_nr fromnumber = iv_from tonumber = iv_to procind = iv_process_ind ) )
                    object    = iv_object
          IMPORTING error     = DATA(ld_error)
                    error_inf = DATA(ls_error)
                    error_iv  = DATA(lt_error_iv)
                    warning   = DATA(ld_warning) ).

      CATCH cx_root INTO DATA(lo_error).
        ev_error_text = lo_error->get_text( ) .
        ev_status = 'E'.
    ENDTRY.
    IF  ev_status IS INITIAL.
      ev_status = 'S'.
    ENDIF.

  ENDMETHOD.

  METHOD create_number_range_object.
    TRY.
        cl_numberrange_objects=>create( EXPORTING attributes = VALUE #( object     = iv_object
                                                                        domlen     = iv_domlen
                                                                        percentage = 10
                                                                        devclass   = iv_package
                                                                        corrnr     = iv_transport )
                                                  obj_text   = VALUE #( langu    = 'E'
                                                                        object   = iv_object
                                                                        txtshort = iv_txtshort
                                                                        txt      = iv_txt )
                                        IMPORTING errors     = DATA(lt_errors)
                                                  returncode = DATA(ld_return) ).
      CATCH cx_number_ranges INTO DATA(lo_error).
        ev_error_text =  lo_error->get_text( ) .
    ENDTRY.
    IF ev_error_text IS INITIAL.
      ev_status = 'S'.
    ELSE.
      ev_status = 'E'.
    ENDIF.

  ENDMETHOD.

  METHOD draw_number.
    TRY.
        cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = '01'
                                                      object      = iv_object
                                            IMPORTING number      = DATA(ld_number)
                                                      returncode  = DATA(ld_rcode) ).

      CATCH cx_root INTO DATA(lo_error).
        ev_error_text =  lo_error->get_text( ).
        ev_status = 'E'.
    ENDTRY.
    IF ev_status IS INITIAL.
      ev_number = ld_number.
      ev_status = 'S'.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
