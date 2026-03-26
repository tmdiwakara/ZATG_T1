*&---------------------------------------------------------------------*
*& Enhancement ZCL_BP_R_PPM_PAY_CERT                                   *
*&---------------------------------------------------------------------*
*& Title        :  Payment Certificate Behv Implementation
*& Item Ref     :  ATG-PPM-ENH-E0007
*& Date         :  01/06/2025
*& Author       :  Vidura Amarakoon
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 12/06/2025   TM6532    DS4K901950   Initial Development
*& 03/02/2026   TM6532    DS4K901950   Total work completed value check
*&---------------------------------------------------------------------*
CLASS zcl_bp_r_ppm_pay_cert DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ppm_paymentcertificate.
  PUBLIC SECTION.

    CLASS-DATA  gs_paycert_wf TYPE z_r_ppm_paymentcertificate.
ENDCLASS.

CLASS zcl_bp_r_ppm_pay_cert IMPLEMENTATION.
ENDCLASS.
