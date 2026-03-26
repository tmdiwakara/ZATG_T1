CLASS lhc_deliverydocument_rbd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR deliverydocument_rbd RESULT result.

*    METHODS action_statuschange FOR MODIFY
*      IMPORTING keys FOR ACTION deliverydocument_rbd~action_statuschange.

ENDCLASS.

CLASS lhc_deliverydocument_rbd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ptp_deliverydocument DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ptp_deliverydocument IMPLEMENTATION.

  METHOD save_modified.
     IF update-deliverydocument_rbd IS  NOT INITIAL.
      LOOP AT update-deliverydocument_rbd ASSIGNING FIELD-SYMBOL(<lf_deliverydocument>).

        zcl_bp_r_ptp_deliverydocument=>raise_event_createchanged(
        it_events = VALUE #( (
        DeliveryDocument =  <lf_deliverydocument>-DeliveryDocument
        ShippingPoint = <lf_deliverydocument>-ShippingPoint
        DeliveryDocumentType = <lf_deliverydocument>-DeliveryDocumentType
        ) ) ).

      ENDLOOP.


    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_purchaseorder.
  PUBLIC SECTION.
    CLASS-METHODS:
      on_createchanged
        IMPORTING
          it_events TYPE zcl_bp_r_ptp_deliverydocument=>gty_createchanged_event.

ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.


  METHOD on_createchanged.

    RAISE ENTITY EVENT z_r_ptp_deliverydocument~createchanged FROM it_events.

  ENDMETHOD.

ENDCLASS.
