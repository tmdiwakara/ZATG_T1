CLASS lsc_z_r_otc_order_payment DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_order_payment IMPLEMENTATION.

  METHOD save_modified.

    DATA : ls_item TYPE zotc_ordpayitm,
           lt_item TYPE STANDARD TABLE OF zotc_ordpayitm.


    IF create-payheader IS NOT INITIAL.

      LOOP AT create-payheader ASSIGNING FIELD-SYMBOL(<lf_create>).
        IF <lf_create>-cardtype IS NOT INITIAL.
          DATA(lv_cardtype) = <lf_create>-cardtype.
        ENDIF.
      ENDLOOP.

      READ ENTITIES OF z_r_otc_order_payment IN LOCAL MODE
      ENTITY payheader BY \_payitem
      ALL FIELDS WITH CORRESPONDING #( create-payheader )
      RESULT DATA(lt_header).

*      MODIFY ENTITIES OF Z_R_OTC_ORDER_PAYMENT IN LOCAL MODE
*       ENTITY PayItem
*      UPDATE FIELDS ( CardType ) WITH VALUE #(   FOR ls_mod IN lt_header
*                                                    ( %tky = ls_mod-%tky
*                                                    CardType = lv_cardtype ) ).

*    LOOP AT lt_header ASSIGNING FIELD-SYMBOL(<lf_header>).
*        ls_item-sales_order = <lf_header>-SalesOrder.
*        ls_item-ecom_order_number = <lf_header>-EcomOrderNumber.
*        ls_item-order_type = <lf_header>-OrderType.
*        ls_item-sales_org = <lf_header>-SalesOrg.
*        ls_item-transcn_type = <lf_header>-TranscnType.
*        ls_item-payment_seq = <lf_header>-PaymentSeq.
*        ls_item-payment_type = <lf_header>-PaymentType.
*        ls_item-seq_no = <lf_header>-SeqNo.
*        ls_item-card_type = lv_cardtype.
*        ls_item-transcn_fname = <lf_header>-TranscnFname.
*        ls_item-transcn_fval = <lf_header>-TranscnFval.
*        APPEND ls_item to lt_item.
*        clear ls_item.
*    ENDLOOP.
*
*
*MODIFY ZOTC_ORDPAYITM FROM TABLE @lt_item .

    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_z_r_otc_order_payment DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_order_payment RESULT result.

ENDCLASS.

CLASS lhc_z_r_otc_order_payment IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.
