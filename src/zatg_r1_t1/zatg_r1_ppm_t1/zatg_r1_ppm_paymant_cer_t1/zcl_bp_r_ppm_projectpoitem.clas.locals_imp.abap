*&---------------------------------------------------------------------*
*& Enhancement Z_R_PPM_PCTYPE                                          *
*&---------------------------------------------------------------------*
*& Title        :  Project PO Item Behv Implementation
*& Item Ref     :  ATG-PPM-ENH-E0007
*& Date         :  01/06/2025
*& Author       :  Vidura Amarakoon
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 12/06/2025   TM6532    DS4K901950   Initial Development
*&---------------------------------------------------------------------*
CLASS lhc_z_i_ppm_subcontractorpayce DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Z_I_PPM_SubContractorPayCert RESULT result.

    METHODS myaction FOR MODIFY
      IMPORTING keys FOR ACTION Z_I_PPM_SubContractorPayCert~myaction.

ENDCLASS.

CLASS lhc_z_i_ppm_subcontractorpayce IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD myaction.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_Z_R_PPM_ProjectPOItem DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Z_R_PPM_ProjectPOItem RESULT result.

ENDCLASS.

CLASS lhc_Z_R_PPM_ProjectPOItem IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_R_PPM_PROJECTPOITEM DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z_R_PPM_PROJECTPOITEM IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
