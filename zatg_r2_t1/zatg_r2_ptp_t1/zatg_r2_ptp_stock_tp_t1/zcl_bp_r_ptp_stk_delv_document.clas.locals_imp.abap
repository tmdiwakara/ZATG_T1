*&-------------------------------------------------------------------------------*
*& Interface : PTP-OB-I0024 Stock Transfer Posting Message from S4 to Marketplace*
*&-------------------------------------------------------------------------------*
*& Title        :  Behavior Implementation for Z_R_PTP_STK_DELV_DOCUMENT
*& Item Ref     :  PTP-OB-I0024
*& Date         :  15-Aug-2025
*& Author       :  Zuber Khan / TM6533
*&-------------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                               *
*&-------------------------------------------------------------------------------*
*& Date         Programmer      Request #     Description                        *
*&-------------------------------------------------------------------------------*
*& XXXXX        XXXXXXX         XXXXXX        XXXXXX
*&-------------------------------------------------------------------------------*

CLASS lhc_StockInventoryDoc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR StockInventoryDoc RESULT result.

ENDCLASS.

CLASS lhc_StockInventoryDoc IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ptp_stk_delv_document DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ptp_stk_delv_document IMPLEMENTATION.

  METHOD save_modified.
     IF update-stockinventorydoc IS  NOT INITIAL.
      LOOP AT update-stockinventorydoc ASSIGNING FIELD-SYMBOL(<lf_deliverydocument>).

        zcl_bp_r_ptp_stk_delv_document=>raise_event_createchanged(
        it_events = VALUE #( (
        DeliveryDocument =  <lf_deliverydocument>-DeliveryDocument
        Plant = <lf_deliverydocument>-Plant
        DeliveryDocumentType = <lf_deliverydocument>-DeliveryDocumentType
        SpecialStockType = <lf_deliverydocument>-SpecialStockType
        MaterialType = <lf_deliverydocument>-MaterialType
        ) ) ).

      ENDLOOP.

    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_ptp_stk_delv_document.

  PUBLIC SECTION.
    CLASS-METHODS:
      on_createchanged
        IMPORTING
          it_events TYPE zcl_bp_r_ptp_stk_delv_document=>gty_createchanged_event.

ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_createchanged.
    RAISE ENTITY EVENT Z_R_PTP_STK_DELV_DOCUMENT~CreateChanged FROM it_events.
  ENDMETHOD.

ENDCLASS.
