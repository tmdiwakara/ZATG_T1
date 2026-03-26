*&---------------------------------------------------------------------------*
*& Interface - PO Create, Update & Cancel Information from Al Tayer to SA    *
*&---------------------------------------------------------------------------*
*& Title        :  Beh. Impl. Class for PO create                            *
*& Item Ref     :  PTP-OB-I0001                                              *
*& Date         :  27/08/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&27/08/2025    Madhavi Kuruppu    DS4K903899     Initial Development        *
*&---------------------------------------------------------------------------*

CLASS zcl_ptp_bp_r_po_sa DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ptp_po_sa.

  TYPES  gty_approved_event  TYPE TABLE FOR EVENT z_r_ptp_po_sa~approved.

  PUBLIC SECTION.
    CLASS-METHODS:
      raise_event
        IMPORTING
          it_events TYPE  gty_approved_event.
ENDCLASS.

CLASS zcl_ptp_bp_r_po_sa IMPLEMENTATION.

  METHOD raise_event.
    lcl_event_handler=>on_approved( it_events = it_events  ).
  ENDMETHOD.

ENDCLASS.


