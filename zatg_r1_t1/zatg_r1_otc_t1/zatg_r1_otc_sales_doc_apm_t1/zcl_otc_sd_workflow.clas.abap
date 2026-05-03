*&---------------------------------------------------------------------------*
*& WorkFlow - Activate Standard BADI for Sales Document Flexible Workflow    *
*&---------------------------------------------------------------------------*
*& Title        :  Class For logics SD approval reason & rejection reason    *
*& Item Ref     :  OTC-W0002                                                 *
*& Date         :  02/06/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&02/06/2025    Madhavi Kuruppu    DS4K900574     Initial Development        *
*&---------------------------------------------------------------------------*
CLASS zcl_otc_sd_workflow DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.
    CLASS-METHODS get_instance
      RETURNING
        VALUE(ro_instance) TYPE REF TO zcl_otc_sd_workflow.

    METHODS so_approval_reason
      IMPORTING
        !is_salesdocument          TYPE tds_bd_sd_apm_head
      CHANGING
        !cs_salesdocapprovalreason TYPE  sd_apm_approval_reason.
  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-DATA go_instance TYPE REF TO zcl_otc_sd_workflow .

    METHODS check_workflow_trigger
      IMPORTING
        !is_salesdocument TYPE tds_bd_sd_apm_head
      RETURNING
        VALUE(rv_trigger) TYPE abap_boolean .
ENDCLASS.



CLASS ZCL_OTC_SD_WORKFLOW IMPLEMENTATION.


  METHOD get_instance.
    " Create instance only once and return the same reference
    IF go_instance IS NOT BOUND.
      go_instance = NEW zcl_otc_sd_workflow( ).
    ENDIF.
    ro_instance = go_instance.
  ENDMETHOD.


  METHOD so_approval_reason.

    " Validate if the Enhancement Object ID is active in the framework
    DATA(lv_enh_sucess) = zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = zcl_atg_otc_constants=>gc_otc_w0002_enh_so_approval ).
    IF lv_enh_sucess = abap_true AND
      check_workflow_trigger( is_salesdocument ) = abap_true.

      " Fetch Order Types and their Approval Request Reasons
      SELECT   propertyval1,  propertyval2
         FROM z_i_ca_parameter
         WHERE actioncode = @zcl_atg_otc_constants=>gc_otc_w0002_action_code
          AND propname1 = @zcl_atg_otc_constants=>gc_otc_w0002_order_type
          AND propname2 = @zcl_atg_otc_constants=>gc_otc_w0002_request_reason
          AND ricefid = @zcl_atg_otc_constants=>gc_otc_w0002_ricef_id
        INTO TABLE @DATA(lt_app_reasons).
      IF sy-subrc = 0.

        IF zcl_otc_sd_workflow_t3=>get_incomplete_status( ) EQ 'C'.
          LOOP AT lt_app_reasons  ASSIGNING FIELD-SYMBOL(<lf_app_reasons>) WHERE propertyval1 = is_salesdocument-salesdocumenttype.
            cs_salesdocapprovalreason = <lf_app_reasons>-propertyval2.
          ENDLOOP.
        ENDIF.

*        "Workflow should not trigger if the SD is incomplete
*        SELECT SINGLE sddocument
*        FROM   z_i_sddocumentincompletionlog
*        WHERE sddocument = @is_salesdocument-salesdocument
*        INTO @DATA(lv_sd).
*
*        IF lv_sd IS  INITIAL.
*
*          LOOP AT lt_app_reasons  ASSIGNING FIELD-SYMBOL(<lf_app_reasons>) WHERE propertyval1 = is_salesdocument-salesdocumenttype.
*            cs_salesdocapprovalreason = <lf_app_reasons>-propertyval2.
*          ENDLOOP.
*        ENDIF.

      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD check_workflow_trigger.
*------------------------------------------------------------------------
* Spec ID          : OTC_W0002
* Author           : Marimuthu Varatharaj(TM6755)
* Func owner       : Sahan Nagodawithana
* Date             : 24-07-2025
* TR Number        : DS4K902746
* Description      : Checking whether the workflow can be triggered or not
*                    based on mode and specific fields
*-----------------------------------------------------------------------

    rv_trigger = zcl_otc_sd_workflow_chk_active=>check_workflow_trigger( is_salesdocument ).
  ENDMETHOD.
ENDCLASS.
