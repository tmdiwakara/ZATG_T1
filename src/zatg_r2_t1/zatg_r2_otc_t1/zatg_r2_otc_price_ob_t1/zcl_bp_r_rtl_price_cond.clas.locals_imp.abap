CLASS lhc_priceconditionrecord DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR priceconditionrecord RESULT result.

    METHODS condrecordchange_action FOR MODIFY
      IMPORTING keys FOR ACTION priceconditionrecord~condrecordchange_action.

ENDCLASS.

CLASS lhc_priceconditionrecord IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD condrecordchange_action.
  "Modify entities is used to call the save modified method
  MODIFY ENTITIES OF z_r_rtl_price_cond IN LOCAL MODE
    ENTITY PriceConditionRecord
    UPDATE FIELDS ( ConditionRateAmount ) WITH VALUE #( FOR ls_key IN keys ( %key = CORRESPONDING #( ls_key ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_rtl_price_cond DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_rtl_price_cond IMPLEMENTATION.

  METHOD save_modified.
   IF update-priceconditionrecord IS  NOT INITIAL.
      LOOP AT update-priceconditionrecord ASSIGNING FIELD-SYMBOL(<lf_priceconditionrecord>).
        zcl_bp_r_rtl_price_cond=>raise_event( it_event_info = VALUE #( (    ConditionRecord = <lf_priceconditionrecord>-ConditionRecord
                                                                            ConditionType = <lf_priceconditionrecord>-ConditionType

                                                                         ) ) ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_rtl_price_cond.
  PUBLIC SECTION.

    CLASS-METHODS on_cond_event
      IMPORTING it_cond_event TYPE zcl_bp_r_rtl_price_cond=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_cond_event.
    RAISE ENTITY EVENT z_r_rtl_price_cond~CondRecordChange FROM it_cond_event.
  ENDMETHOD.

ENDCLASS.
