*&---------------------------------------------------------------------------*
*& Interface - Daily Stock on hand integration from Safe Arrival to Al Tayer *
*&---------------------------------------------------------------------------*
*& Title        :  Class for Application Job of  SFA Daily Stock             *
*& Item Ref     :  PTP-IB-I0008                                              *
*& Date         :  30/09/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&30/09/2025    Madhavi Kuruppu    DS4K905201     Initial Development        *
*&---------------------------------------------------------------------------*
CLASS zcl_ptp_apj_check_file_arrival DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ptp_apj_check_file_arrival IMPLEMENTATION.

  METHOD if_apj_rt_exec_object~execute.

    DATA : lv_capturedate     TYPE d,
           lo_sfa_daily_stock TYPE REF TO zcl_ptp_sfa_daily__stock.

    LOOP AT it_parameters INTO DATA(ls_parameter).

      CASE ls_parameter-selname.
        WHEN 'P_CAPD'. "capture date
          lv_capturedate = ls_parameter-low.
      ENDCASE.

    ENDLOOP.

    "send an email if file is not received.
    CREATE OBJECT lo_sfa_daily_stock.
    lo_sfa_daily_stock->send_file_not_receive_email( lv_capturedate ).

  ENDMETHOD.

  METHOD if_apj_dt_exec_object~get_parameters.

    et_parameter_def = VALUE #(
         ( selname = 'P_CAPD' kind = if_apj_dt_exec_object=>parameter datatype = 'D' length = 8 param_text = 'Capture Date'  changeable_ind = abap_true )
       ).

  ENDMETHOD.

ENDCLASS.
