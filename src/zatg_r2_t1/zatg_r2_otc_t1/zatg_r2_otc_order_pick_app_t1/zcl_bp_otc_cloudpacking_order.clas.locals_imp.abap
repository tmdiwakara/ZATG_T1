CLASS lhc_cloudpacking_order DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR cloudpackingorder RESULT result.

ENDCLASS.

CLASS lhc_cloudpacking_order IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_cloudpacking_order DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_cloudpacking_order IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_order TYPE zcl_bp_otc_cloudpacking_order=>gty_order.

    IF update-cloudpackingorder IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT update-cloudpackingorder ASSIGNING FIELD-SYMBOL(<lf_order>).
      APPEND VALUE #(
          salesdocument     = <lf_order>-salesdocument
          deliverydocument  = <lf_order>-deliverydocument
          salesorganization = <lf_order>-salesorganization
          salesdocumenttype = <lf_order>-salesdocumenttype
          event             = <lf_order>-event
      ) TO lt_order.

    ENDLOOP.

    zcl_bp_otc_cloudpacking_order=>raise_orderchanged( it_event_info = lt_order ).
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_otc_cloudpacking_order.
  PUBLIC SECTION.

    CLASS-METHODS:
      on_orderchanged IMPORTING it_event_info TYPE zcl_bp_otc_cloudpacking_order=>gty_order.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_orderchanged.
    RAISE ENTITY EVENT z_r_otc_cloudpacking_ecomorder~orderchanged FROM it_event_info.
  ENDMETHOD.

ENDCLASS.
