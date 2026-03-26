CLASS lhc_seasonpurchaseperiod_rbh DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR seasonpurchaseperiod_rbh RESULT result.

    METHODS action_statuschange FOR MODIFY
      IMPORTING keys FOR ACTION seasonpurchaseperiod_rbh~action_statuschange.

ENDCLASS.

CLASS lhc_seasonpurchaseperiod_rbh IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD action_statuschange.
   MODIFY ENTITIES OF Z_R_MDA_SEASONPURCHASEPERIOD IN LOCAL MODE
     ENTITY seasonpurchaseperiod_rbh
     UPDATE FIELDS ( CreatedByUser ) WITH VALUE #( FOR ls_key IN keys ( %key = CORRESPONDING #( ls_key ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_mda_seasonpurchaseperi DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_mda_seasonpurchaseperi IMPLEMENTATION.

  METHOD save_modified.

    IF update-seasonpurchaseperiod_rbh IS  NOT INITIAL.
      LOOP AT update-seasonpurchaseperiod_rbh ASSIGNING FIELD-SYMBOL(<lf_seasonpurchaseperiod>).
        zcl_bp_r_purchaseorder=>raise_event(
        it_events = VALUE #( (
        purchaseorder =  <lf_seasonpurchaseperiod>-conditionrecord
        plant = <lf_seasonpurchaseperiod>-purchasingorganization
            ) ) ).
      ENDLOOP.
    ENDIF.
    UNASSIGN <lf_seasonpurchaseperiod>.
    IF create-seasonpurchaseperiod_rbh IS  NOT INITIAL.
      LOOP AT update-seasonpurchaseperiod_rbh ASSIGNING <lf_seasonpurchaseperiod>.
        zcl_bp_r_purchaseorder=>raise_event(
        it_events = VALUE #( (
        purchaseorder =  <lf_seasonpurchaseperiod>-conditionrecord
        plant = <lf_seasonpurchaseperiod>-purchasingorganization
            ) ) ).
      ENDLOOP.
    ENDIF.
    UNASSIGN <lf_seasonpurchaseperiod>.
    IF delete-seasonpurchaseperiod_rbh IS  NOT INITIAL.
      LOOP AT update-seasonpurchaseperiod_rbh ASSIGNING <lf_seasonpurchaseperiod>.
        zcl_bp_r_purchaseorder=>raise_event(
        it_events = VALUE #( (
        purchaseorder =  <lf_seasonpurchaseperiod>-conditionrecord
        plant = <lf_seasonpurchaseperiod>-purchasingorganization
            ) ) ).
      ENDLOOP.
    ENDIF.


  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
