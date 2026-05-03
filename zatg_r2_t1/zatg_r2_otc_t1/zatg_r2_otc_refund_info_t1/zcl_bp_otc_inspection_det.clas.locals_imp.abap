*&-------------------------------------------------------------------------------*
*& Enhancement: OTC-OB-I0048 Material inspection for return order                *
*&-------------------------------------------------------------------------------*
*& Title        :  Behavior Implementation for Z_R_OTC_INSPECTION_DET
*& Item Ref     :  OTC-OB-I0048
*& Date         :  22-DEC-2025
*& Author       :  Rishabh Agarwal/ TM6751
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer    Request #     Description                          *
*&-------------------------------------------------------------------------------*
*& 05-Feb-2025  TM6389        DS4K906040    DEV:OTC-OB-I0048-Refund Information
*&                                              to SFCC & Magento R2
*&-------------------------------------------------------------------------------*
CLASS lhc_inspectiondata DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR inspectiondata RESULT result.

ENDCLASS.

CLASS lhc_inspectiondata IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_inspection_det DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_inspection_det IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_final_inspec_data TYPE zcl_bp_otc_inspection_det=>gty_inspection_data.
    IF update-inspectiondata IS NOT INITIAL.
      DATA(lt_inspectiondata) = update-inspectiondata.
      LOOP AT lt_inspectiondata INTO DATA(ls_data).
        APPEND VALUE #( deliverynumber  = ls_data-deliverynumber
                        deliveryitem    = ls_data-deliveryitem
                        insp_no         = ls_data-inspectionnumber
                        insp_code       = ls_data-inspectioncode
                        fu_code         = ls_data-followupcode
                        refund_control  = ls_data-refundcontrol
                        refund_code     = ls_data-refundcode
                        cmr_quantity    = ls_data-cmrquantity
                        refund_released = ls_data-refundreleased
                        nxt_plant       = ls_data-nextplant
                        qty_inspected   = ls_data-qtyinspected
                        lgort           = ls_data-storagelocation
                      ) TO lt_final_inspec_data.

      ENDLOOP.
      zcl_bp_otc_inspection_det=>raise_event( it_event_info = lt_final_inspec_data ).
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_otc_inspection_det.
  PUBLIC SECTION.
    CLASS-METHODS: on_retinspectiondata IMPORTING it_event_info TYPE zcl_bp_otc_inspection_det=>gty_inspection_data.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_retinspectiondata.
    RAISE ENTITY EVENT z_r_otc_inspection_det~retinspectiondata FROM it_event_info.
  ENDMETHOD.

ENDCLASS.
