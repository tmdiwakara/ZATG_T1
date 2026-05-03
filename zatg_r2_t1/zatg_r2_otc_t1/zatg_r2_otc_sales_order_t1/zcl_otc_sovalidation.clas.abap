*&---------------------------------------------------------------------*
*& Enhancement ZCL_OTC_SOVALIDATION   .                                *
*&---------------------------------------------------------------------*
*& Title        :  Magento & SFCC validations
*& Item Ref     :  ATG-FS-OTC-IB-I0001_E-Comm Order create,
*&                 change from Magento
*& Date         :  05/23/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

CLASS zcl_otc_sovalidation DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    CLASS-METHODS get_instance
      RETURNING
        VALUE(ro_instance) TYPE REF TO zcl_otc_sovalidation.

    METHODS validate_so_ord_type
      IMPORTING
        !is_salesdocument TYPE tds_bd_sls_head
      CHANGING
        !ct_messages      TYPE tdt_bd_sls_message.
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-DATA go_instance TYPE REF TO zcl_otc_sovalidation.
    CONSTANTS gc_error TYPE sd_message_type VALUE 'E' ##NO_TEXT.

ENDCLASS.



CLASS ZCL_OTC_SOVALIDATION IMPLEMENTATION.


  METHOD validate_so_ord_type.
*&---------------------------------------------------------------------*
*& Method VALIDATE_SO_ORD_TYPE.                                *
*&---------------------------------------------------------------------*
*& Title        :  Magento & SFCC validations
*& Item Ref     :  ATG-FS-OTC-IB-I0001_E-Comm Order create,
*&                 change from Magento
*& Date         :  05/23/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*

    IF is_salesdocument IS NOT INITIAL.

      " Validate if the Enhancement Object ID is active in the framework
      DATA(lv_enh_sucess) = zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = zcl_atg_otc_constants=>gc_otc_ib_0001 ).

      IF lv_enh_sucess = abap_true.

        "-- Validate Order Type from parameter Table
        SELECT *  FROM z_i_ca_parameter
          WHERE actioncode = @zcl_atg_otc_constants=>gc_validation
            AND ricefid    = @zcl_atg_otc_constants=>gc_otc_ib_0001
            INTO TABLE @DATA(lt_const_table).

        IF sy-subrc = 0.
          " Validate order type to proceed with duplication check & SO update validation
          READ TABLE lt_const_table WITH KEY propname1 = zcl_atg_otc_constants=>gc_otc_ib_0001_order_type
                                             propertyval1 = is_salesdocument-salesdocumenttype
                     INTO DATA(ls_const).
          IF sy-subrc = 0.

            IF is_salesdocument-salesdocument IS NOT INITIAL.
*              " This is Sales Order Update scenario - (This is commented for the moment need to remove once all Order create & Update ammendments are done)
*              SELECT SINGLE deldoci~referencesddocument, deldoc~overallgoodsmovementstatus FROM i_deliverydocument AS deldoc
*                INNER JOIN i_deliverydocumentitem AS deldoci ON deldoc~deliverydocument = deldoci~deliverydocument
*                WHERE deldoci~referencesddocument = @is_salesdocument-salesdocument
*                INTO @DATA(ls_obdel).
*
*              IF sy-subrc = 0.
*                IF ls_obdel IS NOT INITIAL AND ls_obdel-overallgoodsmovementstatus = TEXT-004.
*                  "Update should not be possible. Need to raise an error since OB delivery already in PGI status.
*                  APPEND VALUE #( messagetype = gc_error
*                                  messagetext = TEXT-003 ) TO ct_messages.
*                ELSE.
*                  " Update OB Delivery, Delivert Priority
*                  DATA(lo_so_wrap) = zcl_otc_sovalidation_wrapper=>get_instance( ).
*                  lo_so_wrap->validate_line_item( ).
*                ENDIF.
*              ELSE.
*
*
*              ENDIF.

            ELSE.
              " This is Sales Order Create scenario and validate Only Reference to check duplicates.
              SELECT SINGLE salesdocument FROM i_salesdocument
                WHERE purchaseorderbycustomer = @is_salesdocument-purchaseorderbycustomer
                INTO @DATA(lv_salesdoc_c).
              IF sy-subrc = 0.
                " Sales Order Create request will fail due to Duplication reference error.
                APPEND VALUE #( messagetype = gc_error
                                messagetext = TEXT-002 ) TO ct_messages.
              ENDIF.
            ENDIF.

          ENDIF.
        ENDIF.

      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD get_instance.
*&---------------------------------------------------------------------*
*& Method GET_INSTANCE .                                *
*&---------------------------------------------------------------------*
*& Title        :  Magento & SFCC validations
*& Item Ref     :  ATG-FS-OTC-IB-I0001_E-Comm Order create,
*&                 change from Magento
*& Date         :  05/23/2025
*& Author       :  Sandaruwan Herath / TM6653
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
    " Create instance only once and return the same reference
    IF go_instance IS NOT BOUND.
      go_instance = NEW zcl_otc_sovalidation( ).
    ENDIF.
    ro_instance = go_instance.
  ENDMETHOD.
ENDCLASS.
