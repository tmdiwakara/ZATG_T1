CLASS lhc_sopush DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR sopush RESULT result.
    METHODS sendsoinfo FOR MODIFY
      IMPORTING keys FOR ACTION sopush~sendsoinfo RESULT result.

ENDCLASS.

CLASS lhc_sopush IMPLEMENTATION.

  METHOD get_instance_authorizations.
   ENDMETHOD.

  METHOD SendSOInfo.

     DATA : lv_salesdocument  TYPE vbeln_va,
            lv_contactkey     TYPE zcontactkey,
            lv_salesordertype TYPE auart,
            lv_orderno        TYPE bstkd,
            lv_shipmentid     TYPE ZSHIPMENTIDS,
            lv_sitelanguage   TYPE ZSITELANGUAGE,
            lv_sono           TYPE vbeln_va.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).
      lv_sono =   <lf_key>-%param-SalesDocument.
    ENDLOOP.

    DATA(lo_send_so) = NEW zcl_otc_so_push_notification(  ).

    CALL METHOD lo_send_so->sendsoinfo
      EXPORTING
        iv_sono           =  lv_sono
      IMPORTING
        ev_salesdocument  = lv_salesdocument
        ev_contactkey     = lv_contactkey
        ev_salesordertype = lv_salesordertype
        ev_orderno        = lv_orderno
        ev_shipmentid     = lv_shipmentid
        ev_sitelanguage   = lv_sitelanguage.


    result = VALUE #( (  %cid = keys[ 1 ]-%cid %param = VALUE #(  SalesDocument  = lv_salesdocument
                                                                  ContactKey     = lv_contactkey
                                                                  SalesOrderType = lv_salesordertype
                                                                  OrderNo        = lv_orderno
                                                                  ShipmentId     = lv_shipmentid
                                                                  SiteLanguage   = lv_sitelanguage
                                                                  ) )  ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_so_push DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_so_push IMPLEMENTATION.

  METHOD save_modified.
   DATA: lt_so       TYPE zcl_bp_r_otc_so_push=>gty_event_info.

    IF update-sopush IS  NOT INITIAL.

      READ TABLE update-sopush ASSIGNING FIELD-SYMBOL(<lf_so>) INDEX 1.

      IF sy-subrc = 0.
        LOOP AT update-sopush ASSIGNING FIELD-SYMBOL(<lf_salesorder>).
          APPEND VALUE #( SONo    = <lf_salesorder>-SalesDocument
                          OMScode =  <lf_salesorder>-OMScode
                          SOCreate =  <lf_salesorder>-SOCreate
                          DeliveryNo = <lf_salesorder>-DeliveryNo
                          ReturnOrderCancel = <lf_salesorder>-ReturnOrderCancel ) TO lt_so .
        ENDLOOP.
          zcl_bp_r_otc_so_push=>raise_event( it_event_info = lt_so ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_otc_so_push.
  PUBLIC SECTION.

    CLASS-METHODS on_create_event
      IMPORTING it_create_event TYPE zcl_bp_r_otc_so_push=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create_event.
    RAISE ENTITY EVENT Z_R_OTC_SO_PUSH~sendSO FROM it_create_event.
  ENDMETHOD.

ENDCLASS.
