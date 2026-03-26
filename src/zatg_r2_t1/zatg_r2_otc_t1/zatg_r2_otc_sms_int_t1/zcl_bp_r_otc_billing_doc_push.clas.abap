*&---------------------------------------------------------------------------*
*& Interface - SMS Integration & PUSH Notification with SFMC                 *
*&---------------------------------------------------------------------------*
*& Title        :  Beh. Impl. Class for Billing Document                     *
*& Item Ref     :  OTC-OB-I0057                                              *
*& Date         :  14/11/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&14/11/2025    Madhavi Kuruppu    DS4K903577     Initial Development        *
*&---------------------------------------------------------------------------*
CLASS zcl_bp_r_otc_billing_doc_push DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_otc_billing_doc_push.
TYPES gty_event_info TYPE TABLE FOR EVENT Z_R_OTC_BILLING_DOC_PUSH~sendBillingDoc.

    CLASS-METHODS raise_event IMPORTING it_event_info TYPE gty_event_info.
ENDCLASS.

CLASS zcl_bp_r_otc_billing_doc_push IMPLEMENTATION.
METHOD raise_event.
    lcl_event_handler=>on_create_event( it_create_event = it_event_info  ).
  ENDMETHOD.
ENDCLASS.
