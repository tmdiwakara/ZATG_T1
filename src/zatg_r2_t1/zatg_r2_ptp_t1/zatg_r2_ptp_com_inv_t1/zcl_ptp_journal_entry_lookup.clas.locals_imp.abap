CLASS lhc_journalentrylookup DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF gc_message_id,
        validation_error TYPE sy-msgid VALUE 'ZATG_PTP',
      END OF gc_message_id.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR journalentrylookup RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE journalentrylookup.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE journalentrylookup.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE journalentrylookup.

    METHODS read FOR READ
      IMPORTING keys FOR READ journalentrylookup RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK journalentrylookup.

    METHODS getjournalentrydata FOR MODIFY
      IMPORTING keys FOR ACTION journalentrylookup~getjournalentrydata RESULT result.
    METHODS getjournalentry FOR READ
      IMPORTING keys FOR FUNCTION journalentrylookup~getjournalentry RESULT result.

    METHODS: validate_purchase_order
      IMPORTING iv_purchase_order TYPE string
      RETURNING VALUE(rv_valid)   TYPE abap_bool,

      validate_material
        IMPORTING iv_material     TYPE string
        RETURNING VALUE(rv_valid) TYPE abap_bool,

      validate_supplier
        IMPORTING iv_supplier     TYPE string
        RETURNING VALUE(rv_valid) TYPE abap_bool.

ENDCLASS.
CLASS lhc_journalentrylookup IMPLEMENTATION.

  METHOD getjournalentrydata.
*    DATA: lt_journal_data TYPE STANDARD TABLE OF z_i_ptp_journal_entry_lookup,
*          ls_input        TYPE z_a_journal_entry_input,
*          lv_error_flag   TYPE abap_bool,
*          lv_message TYPE c LENGTH 256.
*
*    " Read input parameters
*    LOOP AT keys INTO DATA(ls_key).
*      ls_input = CORRESPONDING #( ls_key-%param ).
*
*      " Validate input data
*      IF validate_purchase_order( CONV #( ls_input-purchaseorderbycustomer ) ) = abap_false.
*        lv_error_flag = abap_true.
*        lv_message = |CustomerOrderNo { ls_input-purchaseorderbycustomer } is incorrect|.
**        failed-journalentrylookup = VALUE #( ( %cid = ls_key-%cid ) ).
*        APPEND VALUE #(
*          %msg = new_message(
*            id = gc_message_id-validation_error
*            number = '017'
*            v1 = ls_input-purchaseorderbycustomer
*            severity = if_abap_behv_message=>severity-error )
*        ) TO reported-journalentrylookup.
*      ENDIF.
*
*      IF validate_material( CONV #( ls_input-material ) ) = abap_false.
*        lv_error_flag = abap_true.
**        failed-journalentrylookup = VALUE #( ( %cid = ls_key-%cid ) ).
*        lv_message = |{ lv_message }, Material { ls_input-material  } is incorrect|.
*        APPEND VALUE #(
*          %msg = new_message(
*            id = gc_message_id-validation_error
*            number = '018'
*            v1 = ls_input-material
*            severity = if_abap_behv_message=>severity-error )
*        ) TO reported-journalentrylookup.
*      ENDIF.
*
*      IF validate_supplier( CONV #( ls_input-supplier ) ) = abap_false.
*        lv_error_flag = abap_true.
*        lv_message = |{ lv_message }, Supplier { ls_input-supplier  } is incorrect|.
**        failed-journalentrylookup = VALUE #( ( %cid = ls_key-%cid ) ).
*        APPEND VALUE #(
*          %msg = new_message(
*            id = gc_message_id-validation_error
*            number = '019'
*            v1 = ls_input-supplier
*            severity = if_abap_behv_message=>severity-error )
*        ) TO reported-journalentrylookup.
*      ENDIF.
*
*      " If validation passes, fetch data
*      IF lv_error_flag = abap_false.
*        SELECT * FROM z_i_ptp_journal_entry_lookup
*          WHERE purchaseorderbycustomer = @ls_input-purchaseorderbycustomer
*            AND material = @ls_input-material
*            INTO TABLE @lt_journal_data.
*
*        " Return the fetched data
*        LOOP AT lt_journal_data INTO DATA(ls_journal_data).
*          APPEND VALUE #( %cid  = ls_key-%cid
*                          %param = CORRESPONDING #( ls_journal_data ) ) TO result.
*        ENDLOOP.
*        else.
*        ls_journal_data-IsError = abap_true.
*        ls_journal_data-Message = lv_message.
*           APPEND VALUE #( %cid  = ls_key-%cid
*                          %param = CORRESPONDING #( ls_journal_data ) ) TO result.
*      ENDIF.
*    ENDLOOP.

  ENDMETHOD.

  METHOD validate_material.
    rv_valid = abap_true.

    " Validate Material format and existence
    IF iv_material IS INITIAL.
      rv_valid = abap_false.
      RETURN.
    ENDIF.
    " Check if material exists
    SELECT SINGLE FROM z_i_ptp_journal_entry_lookup
       FIELDS material
       WHERE  material = @iv_material
       INTO @DATA(lv_matnr).

    IF sy-subrc <> 0.
      rv_valid = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD validate_purchase_order.
    rv_valid = abap_true.

    " Validate Purchase Order format and existence
    IF iv_purchase_order IS INITIAL.
      rv_valid = abap_false.
      RETURN.
    ENDIF.
    " Check if purchase order exists
    SELECT SINGLE FROM z_i_ptp_journal_entry_lookup
        FIELDS purchaseorderbycustomer
        WHERE purchaseorderbycustomer = @iv_purchase_order
        INTO @DATA(lv_po).
    IF sy-subrc <> 0.
      rv_valid = abap_false.
    ENDIF.

  ENDMETHOD.

  METHOD validate_supplier.
    rv_valid = abap_true.

    " Validate Supplier format and existence
    IF iv_supplier IS INITIAL.
      rv_valid = abap_false.
      RETURN.
    ENDIF.

    " Check if supplier exists
    SELECT SINGLE supplier
      FROM i_supplier
      WHERE supplier = @iv_supplier
      INTO @DATA(lv_supplier).

    IF sy-subrc <> 0.
      rv_valid = abap_false.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD getjournalentry.
    DATA: lt_journal_data TYPE STANDARD TABLE OF z_i_ptp_journal_entry_lookup,
          ls_input        TYPE z_a_journal_entry_input,
          lv_error_flag   TYPE abap_bool,
          lv_message TYPE c LENGTH 256.

    " Read input parameters
    LOOP AT keys INTO DATA(ls_key).
      ls_input = CORRESPONDING #( ls_key-%param ).

      " Validate input data
      IF validate_purchase_order( CONV #( ls_input-purchaseorderbycustomer ) ) = abap_false.
        lv_error_flag = abap_true.
*        lv_message = |CustomerOrderNo { ls_input-purchaseorderbycustomer } is incorrect|.
        failed-journalentrylookup = VALUE #( ( %cid = ls_key-%cid ) ).
        APPEND VALUE #(
          %msg = new_message(
            id = gc_message_id-validation_error
            number = '017'
            v1 = ls_input-purchaseorderbycustomer
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-journalentrylookup.
      ENDIF.

      IF validate_material( CONV #( ls_input-material ) ) = abap_false.
        lv_error_flag = abap_true.
        failed-journalentrylookup = VALUE #( ( %cid = ls_key-%cid ) ).
*        lv_message = |{ lv_message }, Material { ls_input-material  } is incorrect|.
        APPEND VALUE #(
          %msg = new_message(
            id = gc_message_id-validation_error
            number = '018'
            v1 = ls_input-material
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-journalentrylookup.
      ENDIF.

      IF validate_supplier( CONV #( ls_input-supplier ) ) = abap_false.
        lv_error_flag = abap_true.
*        lv_message = |{ lv_message }, Supplier { ls_input-supplier  } is incorrect|.
        failed-journalentrylookup = VALUE #( ( %cid = ls_key-%cid ) ).
        APPEND VALUE #(
          %msg = new_message(
            id = gc_message_id-validation_error
            number = '019'
            v1 = ls_input-supplier
            severity = if_abap_behv_message=>severity-error )
        ) TO reported-journalentrylookup.
      ENDIF.

      " If validation passes, fetch data
      IF lv_error_flag = abap_false.
        SELECT * FROM z_i_ptp_journal_entry_lookup
          WHERE purchaseorderbycustomer = @ls_input-purchaseorderbycustomer
            AND material = @ls_input-material
            INTO TABLE @lt_journal_data.

        " Return the fetched data
        LOOP AT lt_journal_data INTO DATA(ls_journal_data).
          APPEND VALUE #( %cid  = ls_key-%cid
                          %param = CORRESPONDING #( ls_journal_data ) ) TO result.
        ENDLOOP.
*        else.
*        ls_journal_data-IsError = abap_true.
*        ls_journal_data-Message = lv_message.
*           APPEND VALUE #( %cid  = ls_key-%cid
*                          %param = CORRESPONDING #( ls_journal_data ) ) TO result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.


CLASS lsc_z_i_ptp_journal_entry_look DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ptp_journal_entry_look IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
