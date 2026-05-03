CLASS lhc_transferordershu DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS read FOR READ
      IMPORTING keys FOR READ TransferOrdersHu RESULT result.

    METHODS rba_Transferorder FOR READ
      IMPORTING keys_rba FOR READ TransferOrdersHu\_Transferorder FULL result_requested RESULT result LINK association_links.
ENDCLASS.

CLASS lhc_transferordershu IMPLEMENTATION.
  METHOD read.
    RETURN.
  ENDMETHOD.

  METHOD rba_Transferorder.
    RETURN.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_TransferOrders DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR TransferOrders RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE TransferOrders.

    METHODS read FOR READ
      IMPORTING keys FOR READ TransferOrders RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK TransferOrders.
    METHODS rba_Handlingunits FOR READ
      IMPORTING keys_rba FOR READ TransferOrders\Handlingunits FULL result_requested RESULT result LINK association_links.

    METHODS cba_Handlingunits FOR MODIFY
      IMPORTING entities_cba FOR CREATE TransferOrders\Handlingunits.

    METHODS validate_data IMPORTING is_transfer_order TYPE  z_r_otc_transfer_orders
                          RETURNING VALUE(rv_message) TYPE string.

ENDCLASS.

CLASS lhc_TransferOrders IMPLEMENTATION.

  METHOD get_instance_authorizations.
    RETURN.
  ENDMETHOD.

  METHOD create.
    CONSTANTS lc_success TYPE c LENGTH 1    VALUE 'S'.
    CONSTANTS lc_error   TYPE c LENGTH 1    VALUE 'E'.
    CONSTANTS lc_create  TYPE abp_behv_flag VALUE '01'.

    DATA(lo_po_create_instance) = zcl_otc_rtst_tp_prod_transf=>get_instance( ).
    LOOP AT entities INTO DATA(ls_transfer_order).

      " Validate if key fields are available.
      DATA(lv_message) = validate_data( CORRESPONDING #( ls_transfer_order ) ).
      IF lv_message IS NOT INITIAL.
        reported-transferorders = VALUE #( BASE reported-transferorders
                                           ( %msg    = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text     = lv_message )
                                             %cid    = ls_transfer_order-%cid
                                             %create = lc_create ) ).
      ENDIF.

      " Create ARM STO.
      lo_po_create_instance->post_arm_sto( EXPORTING is_transfer_order = CORRESPONDING #( ls_transfer_order )
                                           IMPORTING es_transfer_order = DATA(ls_tp_transfer)
                                                     et_return         = DATA(lt_return)
                                                     ev_po_number      = DATA(lv_po_number) ).

      IF lv_po_number IS INITIAL.
        " Report Error.
        reported-transferorders = VALUE #( BASE reported-transferorders
                                           FOR ls_return IN lt_return WHERE ( type = lc_error )
                                           ( %msg    = new_message( id       = ls_return-id
                                                                    number   = ls_return-number
                                                                    severity = if_abap_behv_message=>severity-error
                                                                    v1       = ls_return-message_v1
                                                                    v2       = ls_return-message_v2
                                                                    v3       = ls_return-message_v3
                                                                    v4       = ls_return-message_v4 )

                                             %cid    = ls_transfer_order-%cid
                                             %create = lc_create ) ).
      ELSE.
        " Report Success
        mapped-transferorders = VALUE #( ( %cid              = ls_transfer_order-%cid
                                           storeid           = ls_transfer_order-Storeid
                                           ProductTransferId = ls_tp_transfer-product_transfer_id
                                           OrderId           = lv_po_number ) ).
        reported-transferorders = VALUE #( BASE reported-transferorders
                                           FOR ls_return IN lt_return WHERE ( type = lc_success )
                                           ( %msg    = new_message( id       = ls_return-id
                                                                    number   = ls_return-number
                                                                    severity = if_abap_behv_message=>severity-success
                                                                    v1       = ls_return-message_v1
                                                                    v2       = ls_return-message_v2
                                                                    v3       = ls_return-message_v3
                                                                    v4       = ls_return-message_v4 )

                                             %cid    = ls_transfer_order-%cid
                                             %create = lc_create ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    RETURN.
  ENDMETHOD.

  METHOD lock.
    RETURN.
  ENDMETHOD.

  METHOD validate_data.
    DATA(lo_po_create_instance) = zcl_otc_rtst_tp_prod_transf=>get_instance( ).
    DATA(lv_store_id) = is_transfer_order-storeid.

    " Validate Initial Value.
    rv_message = COND #( WHEN lv_store_id IS INITIAL THEN
                           'StoreId is initial'
                         WHEN is_transfer_order-ReceivingSiteId IS INITIAL THEN
                           'Receiving SiteId is initial'
                         WHEN is_transfer_order-StorageLocationid IS INITIAL THEN
                           'Storage Location is initial'
                         WHEN is_transfer_order-ReasonCode IS INITIAL THEN
                           'Reasoncode is initial'
                         WHEN is_transfer_order-storeid = is_transfer_order-ReceivingSiteId THEN
                           |The receiving site must be different to the sending site { lv_store_id }|
                         ELSE
                           '' ).

    " Validate authorization check for Store Id
    DATA(ls_return) = lo_po_create_instance->check_authorization_for_store( CHANGING cv_store_id = lv_store_id ).
    IF ls_return IS NOT INITIAL.
      rv_message = ls_return-message.
    ENDIF.

    " Validate Receiving Site
    SELECT SINGLE @abap_true FROM i_plant
      WHERE plant = @is_transfer_order-ReceivingSiteId
      INTO @DATA(lv_site_exist). "#EC CI_SUBRC
    IF lv_site_exist = abap_false.
      rv_message = |The receiving site { is_transfer_order-ReceivingSiteId } does not exist|.
    ENDIF.


  ENDMETHOD.

  METHOD rba_Handlingunits.
  ENDMETHOD.

  METHOD cba_Handlingunits.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_Z_R_OTC_TRANSFER_ORDERS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_Z_R_OTC_TRANSFER_ORDERS IMPLEMENTATION.

  METHOD finalize.
    RETURN.
  ENDMETHOD.

  METHOD check_before_save.
    RETURN.
  ENDMETHOD.

  METHOD save.
    RETURN.
  ENDMETHOD.

  METHOD cleanup.
    RETURN.
  ENDMETHOD.

  METHOD cleanup_finalize.
    RETURN.
  ENDMETHOD.

ENDCLASS.
