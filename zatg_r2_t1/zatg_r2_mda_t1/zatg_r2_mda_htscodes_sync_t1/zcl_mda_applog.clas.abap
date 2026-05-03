*&---------------------------------------------------------------------*
*& Interface - Material master outbound (HTS CODES) Integration from
*&           S4/HANA to Vendor Portal.                                 *
*&---------------------------------------------------------------------*
*& Title        :  Helper Class For Saving Application Job Logs
*& Item Ref     :  MDM_MDA-OB-I0061
*& Date         :  02/28/2025
*& Author       :  A.A.Vidura/TM6532
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 02/28/2025   A.A. Vidura   DS4K901005  DEV:MDA-OB-10061-HTS Code-R2 *
*&---------------------------------------------------------------------*
CLASS zcl_mda_applog DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS save_message_log IMPORTING
                               io_message TYPE REF TO  zcl_mda_message.
    METHODS save_text_log IMPORTING
                            iv_text     TYPE String
                            iv_severity TYPE  if_bali_message_setter=>ty_severity.

    METHODS save_log IMPORTING
                            iv_id       TYPE  if_bali_message_setter=>ty_id
                            iv_sererity TYPE  if_bali_message_setter=>ty_severity
                            iv_number   TYPE  if_bali_message_setter=>ty_number.

    METHODS constructor
      IMPORTING
        !io_object    TYPE cl_bali_header_setter=>ty_object
        !io_subobject TYPE cl_bali_header_setter=>ty_subobject.
  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA:mo_log TYPE REF TO if_bali_log.
    .
ENDCLASS.

CLASS zcl_mda_applog IMPLEMENTATION.
  METHOD constructor.
    TRY.
        mo_log = cl_bali_log=>create_with_header( cl_bali_header_setter=>create( object = io_object subobject = io_subobject ) ).
      CATCH cx_bali_runtime.
    ENDTRY.
  ENDMETHOD.

  METHOD save_message_log.
    TRY.

        DATA(lo_message) = cl_bali_message_setter=>create_from_bapiret2( message_data = io_message->get_message( )  ).
        mo_log->add_item( item = lo_message ).
        cl_bali_log_db=>get_instance( )->save_log( log = mo_log assign_to_current_appl_job = abap_true ).

        "COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(lx_bali_runtime).
        "handle exception
    ENDTRY.
  ENDMETHOD.

  METHOD save_text_log.
    TRY.
        DATA: lv_errtext TYPE c LENGTH 200 .
        lv_errtext   = iv_text.

        DATA(lo_error_msg) = cl_bali_free_text_setter=>create( severity = iv_severity text = lv_errtext ).

        mo_log->add_item( item = lo_error_msg ).
        cl_bali_log_db=>get_instance( )->save_log( log = mo_log assign_to_current_appl_job = abap_true ).
        "COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(lx_bali_runtime).
        "handle exception
    ENDTRY.
  ENDMETHOD.

  METHOD save_log.

    TRY.

        DATA(lo_message) = cl_bali_message_setter=>create( severity = iv_sererity
                                                              id = iv_id
                                                              number = iv_number ).

        mo_log->add_item( item = lo_message ).

        cl_bali_log_db=>get_instance( )->save_log( log = mo_log assign_to_current_appl_job = abap_true ).
        "COMMIT WORK.

      CATCH cx_bali_runtime INTO DATA(lx_bali_runtime).
        "handle exception
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
