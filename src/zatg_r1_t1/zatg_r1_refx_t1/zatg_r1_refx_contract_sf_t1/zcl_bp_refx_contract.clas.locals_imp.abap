CLASS lhc_contract DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR contract RESULT result.

    METHODS createcontract FOR MODIFY
      IMPORTING keys FOR ACTION contract~createcontract RESULT result.

ENDCLASS.

CLASS lhc_contract IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD createcontract.

    DATA : ls_contract   TYPE zrefxcontract_s,
           lv_ofid       TYPE zrefxcontract_s-sapofferid,
           lv_contractid TYPE zrefxcontract_s-sapcontractid,
           ls_response   TYPE z_a_refx_contract_out,
           lv_message    TYPE char256,
           lv_stored     TYPE recabool.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).

      ls_contract-sapofferid =   <lf_key>-%param-sapofferid.
      ls_contract-sapofferid = |{  ls_contract-sapofferid ALPHA = IN }|.
      ls_contract-sapcontractid =   <lf_key>-%param-sapcontractid. "ContractID is available in update scenario only
      ls_contract-sapcontractid = |{  ls_contract-sapcontractid ALPHA = IN }|.
      ls_contract-condition = CORRESPONDING #( keys[ 1 ]-%param-condition ).
      ls_contract-companycode =   <lf_key>-%param-companycode.

    ENDLOOP.

    DATA(lo_contract_create) = NEW zcl_refx_contract_create( ).
    IF ls_contract-sapcontractid IS INITIAL .
      lo_contract_create->create_contract( EXPORTING is_contract = ls_contract
                                         IMPORTING ev_contractid = lv_contractid
                                         ev_message = lv_message ).
      IF lv_contractid IS NOT INITIAL.
        ls_response-sapcontractid = lv_contractid.
        MESSAGE i005(zatg_refx) INTO ls_response-syncstatus."Contract Creation - Success
      ELSE.
        MESSAGE i006(zatg_refx) INTO ls_response-syncstatus. "Contract Creation - Fail
        ls_response-syncfaileddetail = lv_message.
        ls_response-syncfailcode = 400.
      ENDIF.

      result = VALUE #( (  %cid = keys[ 1 ]-%cid   %param = ls_response ) ).
    ELSE.
      lo_contract_create->update_contract( EXPORTING is_contract = ls_contract
                                        IMPORTING ev_stored = lv_stored
                                        ev_message = lv_message ).
      IF lv_stored IS NOT INITIAL.
        ls_response-sapcontractid = ls_contract-sapcontractid.
        MESSAGE i007(zatg_refx) INTO ls_response-syncstatus. "Contract Update - Success
      ELSE.
        MESSAGE i008(zatg_refx) INTO ls_response-syncstatus. "Contract Update - Fail
        ls_response-syncfaileddetail = lv_message.
      ENDIF.
      result = VALUE #( (  %cid = keys[ 1 ]-%cid   %param = ls_response ) ).

    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_refx_contract DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_refx_contract IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
