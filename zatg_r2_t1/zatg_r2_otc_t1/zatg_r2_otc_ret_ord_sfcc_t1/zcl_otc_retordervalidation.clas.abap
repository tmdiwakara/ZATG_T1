*&---------------------------------------------------------------------*
*& Enhancement zcl_otc_retordervalidation   .                                *
*&---------------------------------------------------------------------*
*& Title        :  SFCC validations
*& Item Ref     :  ATG-FS-OTC-IB-I0009 & ATG-FS-OTC-IB-I0008
*&                 Return Order create, change from SFCC and Magento
*& Date         :  04/07/2025
*& Author       :  Deepthi G / TM6701
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
CLASS zcl_otc_retordervalidation DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    CLASS-METHODS get_instance
      RETURNING
        VALUE(ro_instance) TYPE REF TO zcl_otc_retordervalidation.

    METHODS validate_ret_ord_type
      IMPORTING
        !is_salesdocument TYPE tds_bd_sls_head
      CHANGING
        !ct_messages      TYPE tdt_bd_sls_message.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA go_instance TYPE REF TO zcl_otc_retordervalidation.
    CONSTANTS gc_error TYPE sd_message_type VALUE 'E' ##NO_TEXT.

ENDCLASS.



CLASS zcl_otc_retordervalidation IMPLEMENTATION.
  METHOD get_instance.
*&---------------------------------------------------------------------*
*& Enhancement zcl_otc_retordervalidation   .                                *
*&---------------------------------------------------------------------*
*& Title        :  SFCC validations
*& Item Ref     :  ATG-FS-OTC-IB-I0009 & ATG-FS-OTC-IB-I0008
*&                 Return Order create, change from SFCC and Magento
*& Date         :  04/07/2025
*& Author       :  Deepthi G / TM6701
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
    " Create instance only once and return the same reference
    IF go_instance IS NOT BOUND.
      go_instance = NEW zcl_otc_retordervalidation( ).
    ENDIF.
    ro_instance = go_instance.
  ENDMETHOD.

  METHOD validate_ret_ord_type.
*&---------------------------------------------------------------------*
*& Enhancement zcl_otc_retordervalidation   .                                *
*&---------------------------------------------------------------------*
*& Title        :  SFCC validations
*& Item Ref     :  ATG-FS-OTC-IB-I0009_Return Order create,
*&                 change from SFCC
*& Date         :  04/07/2025
*& Author       :  Deepthi G / TM6701
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
    IF is_salesdocument IS NOT INITIAL.
      "Validate if the Enhancement Object ID is active in the framework
      DATA(lv_enh_sucess_i0009) = zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = zcl_atg_otc_constants=>gc_otc_ib_i0009 ).
      DATA(lv_enh_sucess_i0008) = zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = zcl_atg_otc_constants=>gc_otc_ib_i0008 ).

      IF lv_enh_sucess_i0009 = abap_true OR lv_enh_sucess_i0008 = abap_true.
        "Validate Order Type from parameter Table
        SELECT *  FROM z_i_ca_parameter
          WHERE actioncode = @zcl_atg_otc_constants=>gc_validation
            AND ( ricefid    = @zcl_atg_otc_constants=>gc_otc_ib_i0009 OR ricefid = @zcl_atg_otc_constants=>gc_otc_ib_i0008 )
            INTO TABLE @DATA(lt_const_table).

        IF sy-subrc = 0.
          "Validate Return order type to proceed with duplication check & Return SO update validation
          READ TABLE lt_const_table WITH KEY propname1 = zcl_atg_otc_constants=>gc_otc_ib_i0009_order_type
                                             propertyval1 = is_salesdocument-salesdocumenttype
                     INTO DATA(ls_const).
          IF sy-subrc = 0.

            IF is_salesdocument-salesdocument IS NOT INITIAL.
              "This is Return Order Update scenario, validate both matching SalesOrder & CustomerReference

            ELSE.
              "This is Return Order Create scenario and validate Only Reference to check duplicates.
              SELECT SINGLE salesdocument FROM i_salesdocument
                WHERE purchaseorderbycustomer = @is_salesdocument-purchaseorderbycustomer
                INTO @DATA(lv_salesdoc_c).
              IF sy-subrc = 0.
                "Return Order Create request will fail due to Duplication reference error.
                APPEND VALUE #( messagetype = gc_error
                                messagetext = TEXT-001 ) TO ct_messages.
              ENDIF.
            ENDIF.

          ENDIF.
        ENDIF.

      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
