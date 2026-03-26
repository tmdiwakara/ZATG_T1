CLASS lhc_delivery DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR delivery RESULT result.

ENDCLASS.

CLASS lhc_delivery IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_delivery_push DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_delivery_push IMPLEMENTATION.

  METHOD save_modified.
   DATA: lt_del       TYPE zcl_bp_r_otc_delivery_push=>gty_event_info.

    IF update-delivery IS  NOT INITIAL.

      READ TABLE update-delivery ASSIGNING FIELD-SYMBOL(<lf_del>) INDEX 1.

      IF sy-subrc = 0.

        LOOP AT update-delivery ASSIGNING FIELD-SYMBOL(<lf_delivery>).
          APPEND VALUE #(  deliveryno  = <lf_delivery>-deliverydocument
          OMScode =  <lf_delivery>-OMScode ) TO lt_del .
        ENDLOOP.

          zcl_bp_r_otc_delivery_push=>raise_event( it_event_info = lt_del ).

      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_otc_delivery_push.
  PUBLIC SECTION.

    CLASS-METHODS on_create_event
      IMPORTING it_create_event TYPE zcl_bp_r_otc_delivery_push=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create_event.
    RAISE ENTITY EVENT Z_R_OTC_DELIVERY_PUSH~sendDelivery FROM it_create_event.
  ENDMETHOD.

ENDCLASS.
