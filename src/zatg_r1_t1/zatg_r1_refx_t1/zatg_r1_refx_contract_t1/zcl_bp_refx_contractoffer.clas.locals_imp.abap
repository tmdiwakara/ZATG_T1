CLASS lhc_contractoffer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR contractoffer RESULT result.

    METHODS createcontractoffer FOR MODIFY
      IMPORTING keys FOR ACTION contractoffer~createcontractoffer RESULT result.

ENDCLASS.

CLASS lhc_contractoffer IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD createcontractoffer.

    DATA : ls_contractoffer TYPE zrefxcontractoffer_s,
           lv_ofid          TYPE zrefxcontractoffer_s-offerid,
           ls_response      TYPE z_a_refx_contractofferout,
           lv_message       TYPE char256,
           lv_stored        TYPE recabool.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).

      ls_contractoffer-offerid =   <lf_key>-%param-offerid. "OfferID is available in update scenario only
      ls_contractoffer-contracttype =   <lf_key>-%param-contracttype.
      ls_contractoffer-companycode =   <lf_key>-%param-companycode.
      ls_contractoffer-sfofferid =   <lf_key>-%param-sfofferid.
      ls_contractoffer-contractstatus =   <lf_key>-%param-contractstatus.
      ls_contractoffer-contractdescription =   <lf_key>-%param-contractdescription.
      ls_contractoffer-contractstartdate =   <lf_key>-%param-contractstartdate.
      ls_contractoffer-contractenddate =   <lf_key>-%param-contractenddate.
      ls_contractoffer-sappartnernumber =   <lf_key>-%param-sappartnernumber.
      ls_contractoffer-sappartnerrole =   <lf_key>-%param-sappartnerrole.
      ls_contractoffer-contractversion =   <lf_key>-%param-contractversion.
      ls_contractoffer-oldsfcnid = <lf_key>-%param-oldsfofferid.

    ENDLOOP.

    ls_contractoffer-unit = CORRESPONDING #( keys[ 1 ]-%param-unit ).
    ls_contractoffer-condition = CORRESPONDING #( keys[ 1 ]-%param-condition ).

    DATA(lo_of_create) = NEW zcl_refx_contract_offer_create( ).
    IF ls_contractoffer-offerid IS INITIAL .
      lo_of_create->create_contract_offer( EXPORTING is_contractoffer = ls_contractoffer
                                         IMPORTING ev_ofid = lv_ofid
                                         ev_message = lv_message ).
      IF lv_ofid IS NOT INITIAL.
        ls_response-offerid = lv_ofid.
        MESSAGE i000(zatg_refx) INTO ls_response-syncstatus."Offer Creation - Success
      ELSE.
        MESSAGE i001(zatg_refx) INTO ls_response-syncstatus. "Offer Creation - Fail
        ls_response-syncfaileddetail = lv_message.
      ENDIF.


      result = VALUE #( (  %cid = keys[ 1 ]-%cid   %param = ls_response ) ).
    ELSE.
      lo_of_create->update_contract_offer( EXPORTING is_contractoffer = ls_contractoffer
                                        IMPORTING ev_stored = lv_stored
                                        ev_message = lv_message ).
      IF lv_stored IS NOT INITIAL.
        ls_response-offerid = ls_contractoffer-offerid.
        MESSAGE i002(zatg_refx) INTO ls_response-syncstatus. "Offer Update - Success
      ELSE.
        MESSAGE i003(zatg_refx) INTO ls_response-syncstatus. "Offer Update - Fail
        ls_response-syncfaileddetail = lv_message.
      ENDIF.
      result = VALUE #( (  %cid = keys[ 1 ]-%cid   %param = ls_response ) ).

    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_refx_contractoffer DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_refx_contractoffer IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
