*&---------------------------------------------------------------------------*
*& Interface - Price Outbound from S4 to Kiehl's                             *
*&---------------------------------------------------------------------------*
*& Title        :  Beh. Impl. Class for Sales Price Cond Custom Event        *
*& Item Ref     :  RTL-OB-I0017                                              *
*& Date         :  09/07/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&09/07/2025    Madhavi Kuruppu    DS4K902237     Initial Development        *
*&---------------------------------------------------------------------------*
CLASS zcl_bp_r_rtl_price_cond DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_rtl_price_cond.
PUBLIC SECTION.
    TYPES gty_event_info TYPE TABLE FOR EVENT z_r_rtl_price_cond~CondRecordChange.

    CLASS-METHODS raise_event IMPORTING it_event_info TYPE gty_event_info.
ENDCLASS.

CLASS zcl_bp_r_rtl_price_cond IMPLEMENTATION.
METHOD raise_event.
    lcl_event_handler=>on_cond_event( it_cond_event = it_event_info  ).
  ENDMETHOD.
ENDCLASS.
