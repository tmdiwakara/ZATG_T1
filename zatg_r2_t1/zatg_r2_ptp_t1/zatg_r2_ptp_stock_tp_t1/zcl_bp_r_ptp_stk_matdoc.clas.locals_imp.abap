*&-------------------------------------------------------------------------------*
*& Interface : PTP-OB-I0024 Stock Transfer Posting Message from S4 to Marketplace*
*&-------------------------------------------------------------------------------*
*& Title        :  Behavior Implementation for Z_R_PTP_STK_MATDOC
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

CLASS lhc_materialdocstock DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR materialdocstock RESULT result.

ENDCLASS.

CLASS lhc_materialdocstock IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ptp_stk_materialdoc DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ptp_stk_materialdoc IMPLEMENTATION.

  METHOD save_modified.
    IF update-materialdocstock IS  NOT INITIAL.
      LOOP AT update-materialdocstock ASSIGNING FIELD-SYMBOL(<lf_materialdocstock>).

        zcl_bp_r_ptp_stk_matdoc=>raise_event_create(
        it_events = VALUE #( (
        materialdocument =  <lf_materialdocstock>-materialdocument
        materialdocumentitem = <lf_materialdocstock>-materialdocumentitem
        vendor = <lf_materialdocstock>-vendor
        plant = <lf_materialdocstock>-plant
        goodsmovementtype = <lf_materialdocstock>-goodsmovementtype
        specialstocktype = <lf_materialdocstock>-specialstocktype
        ) ) ).

      ENDLOOP.

    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_ptp_stk_matdoc.

  PUBLIC SECTION.
    CLASS-METHODS:
      on_create
        IMPORTING
          it_events TYPE zcl_bp_r_ptp_stk_matdoc=>gty_create_event.

ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create.
    RAISE ENTITY EVENT z_r_ptp_stk_materialdoc~create FROM it_events.
  ENDMETHOD.

ENDCLASS.
