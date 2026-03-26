CLASS lhc_purchaseorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR purchaseorder RESULT result.

ENDCLASS.

CLASS lhc_purchaseorder IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_purchaseorder DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_purchaseorder IMPLEMENTATION.

  METHOD save_modified.

    IF update-purchaseorder IS  NOT INITIAL.
      LOOP AT update-purchaseorder ASSIGNING FIELD-SYMBOL(<lf_purchaseorder>).

        zcl_bp_r_purchaseorder=>raise_event(
        it_events = VALUE #( (
        purchaseorder =  <lf_purchaseorder>-purchaseorder
        plant = <lf_purchaseorder>-plant
        purchaseordertype = <lf_purchaseorder>-purchaseordertype
            ) ) ).

        zcl_bp_r_purchaseorder=>raise_event_createchanged(
        it_events = VALUE #( (
        purchaseorder =  <lf_purchaseorder>-purchaseorder
        plant = <lf_purchaseorder>-plant
        interfacetype = <lf_purchaseorder>-interfacetype
        purchaseordertype = <lf_purchaseorder>-purchaseordertype
        ) ) ).

        zcl_bp_r_purchaseorder=>raise_event_createchangedsto(
        it_events = VALUE #( (
        purchaseorder =  <lf_purchaseorder>-purchaseorder
        plant = <lf_purchaseorder>-plant
        interfacetype = <lf_purchaseorder>-interfacetype
        purchaseordertype = <lf_purchaseorder>-purchaseordertype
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
      on_createchangedsto
        IMPORTING
          it_events TYPE zcl_bp_r_purchaseorder=>gty_createchangedsto_event,
      on_createchanged
        IMPORTING
          it_events TYPE zcl_bp_r_purchaseorder=>gty_createchanged_event,
      on_approved
        IMPORTING
          it_events TYPE zcl_bp_r_purchaseorder=>gty_approved_event.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.
  METHOD on_approved.

    RAISE ENTITY EVENT z_r_purchaseorder~approved FROM it_events.

  ENDMETHOD.

  METHOD on_createchanged.

    RAISE ENTITY EVENT z_r_purchaseorder~createchanged FROM it_events.

  ENDMETHOD.

  METHOD on_createchangedsto.

    RAISE ENTITY EVENT z_r_purchaseorder~createchangedsto FROM it_events.

  ENDMETHOD.
ENDCLASS.
