CLASS lhc_priceconditionrec DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR priceconditionrec RESULT result.

    METHODS condrecchange_act FOR MODIFY
      IMPORTING keys FOR ACTION priceconditionrec~condrecchange_act.

ENDCLASS.

CLASS lhc_priceconditionrec IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD condrecchange_act.
    MODIFY ENTITIES OF z_r_ret_price_cond IN LOCAL MODE
        ENTITY priceconditionrec
        UPDATE FIELDS ( conditionrateamount ) WITH VALUE #( FOR ls_key IN keys ( %key = CORRESPONDING #( ls_key ) ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ret_price_cond DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ret_price_cond IMPLEMENTATION.

  METHOD save_modified.
    IF update-priceconditionrec IS  NOT INITIAL.
      LOOP AT update-priceconditionrec ASSIGNING FIELD-SYMBOL(<lf_priceconditionrecord>).
        zcl_bp_r_ret_price_cond=>raise_event( it_event_info = VALUE #( (    conditionrecord = <lf_priceconditionrecord>-conditionrecord
                                                                            conditiontype = <lf_priceconditionrecord>-conditiontype

                                                                         ) ) ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_ret_price_cond.
  PUBLIC SECTION.

    CLASS-METHODS on_cond_event
      IMPORTING it_cond_event TYPE zcl_bp_r_ret_price_cond=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_cond_event.
    RAISE ENTITY EVENT z_r_ret_price_cond~CondRecChange FROM it_cond_event.
  ENDMETHOD.

ENDCLASS.
