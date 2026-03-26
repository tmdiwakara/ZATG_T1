CLASS lhc_shipment DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR shipment RESULT result.

    METHODS sendshipmentinfo FOR MODIFY
      IMPORTING keys FOR ACTION shipment~sendshipmentinfo RESULT result.

ENDCLASS.

CLASS lhc_shipment IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD sendshipmentinfo.

    DATA : lv_delno TYPE vbeln_vl,
           ls_main  TYPE zrtr_ship_main_s,
           lt_item  TYPE zrtr_ship_item_t.



    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).
      lv_delno =   <lf_key>-%param-deliveryno.
    ENDLOOP.

    DATA(lo_send_shipment) = NEW zcl_otc_send_shipment_details(  ).

    CALL METHOD lo_send_shipment->sendshipment
      EXPORTING
        iv_delno = lv_delno
      IMPORTING
        es_main  = ls_main
        et_item  = lt_item.
    result = VALUE #( (  %cid = keys[ 1 ]-%cid %param = VALUE #(  itemdetail           = CORRESPONDING #(  lt_item )
                                                                  orderid              =   ls_main-orderid
                                                                  invoicefilename      =   ls_main-invoicefilename
                                                                  invoiceid            =   ls_main-invoiceid
                                                                  invoicedate          =   ls_main-invoicedate
                                                                  invoiceformat        =   ls_main-invoiceformat
                                                                  invoiceimage         =   ls_main-invoiceimage
                                                                  currency             =   ls_main-currency
                                                                  weight               =   ls_main-weight
                                                                  deliverydocumenttype =   ls_main-deliverydocumenttype
                                                                  documentcategory     =   ls_main-documentcategory
                                                                  issend               =   ls_main-issend
                                                                  ) )  ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_ship_inv DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_ship_inv IMPLEMENTATION.

  METHOD save_modified.

    DATA: lt_del       TYPE zcl_bp_ship_inv=>gty_event_info.

    IF update-shipment IS  NOT INITIAL.

      READ TABLE update-shipment ASSIGNING FIELD-SYMBOL(<lf_ship>) INDEX 1.

      IF sy-subrc = 0.

        SELECT SINGLE deliverydocumenttype , sddocumentcategory
           FROM   i_deliverydocument
             WHERE deliverydocument =  @<lf_ship>-deliverydocument
                INTO @DATA(ls_deldoc).
        IF sy-subrc = 0.
          LOOP AT update-shipment ASSIGNING FIELD-SYMBOL(<lf_shipment>).
            APPEND VALUE #(  deliveryno  = <lf_shipment>-deliverydocument  ) TO lt_del .
          ENDLOOP.

          IF ls_deldoc-sddocumentcategory = 'J'.
            zcl_bp_ship_inv=>raise_event( it_event_info = lt_del ).
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_ship_inv.
  PUBLIC SECTION.

    CLASS-METHODS on_create_event
      IMPORTING it_create_event TYPE zcl_bp_ship_inv=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create_event.
    RAISE ENTITY EVENT z_r_ship_inv~sendshipment FROM it_create_event.
  ENDMETHOD.

ENDCLASS.
