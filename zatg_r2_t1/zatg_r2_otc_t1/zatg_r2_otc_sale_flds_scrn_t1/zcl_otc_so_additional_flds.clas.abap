*&---------------------------------------------------------------------*
*& Class           zcl_otc_so_additional_flds                          *
*&---------------------------------------------------------------------*
*& Title        :  Capture SO item additional fields
*& Item Ref     :  OTC-E0011
*& Date         :  03/25/2025
*& Author       :  SumuduR - TM6638
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
*&---------------------------------------------------------------------*
class ZCL_OTC_SO_ADDITIONAL_FLDS definition
  public
  final
  create public .

public section.

  class-methods GET_INSTANCE
    returning
      value(RO_INSTANCE) type ref to ZCL_OTC_SO_ADDITIONAL_FLDS .
  methods SALES_ITEM_ECOM_ADDI_FIELDS
    importing
      !IS_SALESDOCUMENT type TDS_BD_SLS_HEAD
    changing
      !CT_FIELD_PROPERTIES type TDT_BD_SLS_FIELD_PROPERTIES .
  methods BILL_ITEM_ECOM_ADDI_FIELDS
    importing
      !IS_SALESDOCUMENT type TDS_BD_SLS_HEAD
    changing
      !CT_FIELD_PROPERTIES type TDT_BD_SLS_FIELD_PROPERTIES .
  methods DEL_HED_ECOM_ADDI_FIELDS
    importing
      !IS_DELIVERYDOCUMENT type TDS_BD_DELIVERY_HEAD
      !IT_FIELD_PROPERTIES_IN type SHP_EXT_FIELD_PROPERTIES_T
    changing
      !CT_FIELD_PROPERTIES_OUT type SHP_EXT_FIELD_PROPERTIES_T .
  methods CHECK_UPDATE_ECOM_FIELDS
    importing
      !IT_SALESDOCUMENTITEMS type TDT_BD_SLS_ITEM
      !IS_SALESDOCUMENT type TDS_BD_SLS_HEAD
      !IV_PROCESSING_MODE type SD_DOCUMENT_PROCESSING_MODE
    changing
      !CT_MESSAGES type TDT_BD_SLS_MESSAGE .
  methods DEL_ITEMS_MODIFY
    importing
      !IS_DELIVERYDOCUMENT type TDS_BD_DELIVERY_HEAD optional
      !IS_DELIVERYDOCUMENT_ITEM_IN type TDS_BD_DELIVERY_ITEM
    changing
      !CS_DELIVERYDOCUMENT_ITEM_OUT type TDS_BD_DELIVERY_ITEM .
  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-DATA go_instance TYPE REF TO zcl_otc_so_additional_flds .
ENDCLASS.



CLASS ZCL_OTC_SO_ADDITIONAL_FLDS IMPLEMENTATION.


  METHOD get_instance.
    " Create instance only once and return the same reference
    IF go_instance IS NOT BOUND.
      go_instance = NEW zcl_otc_so_additional_flds( ).
    ENDIF.
    ro_instance = go_instance.
  ENDMETHOD.


  METHOD sales_item_ecom_addi_fields.

    DATA :lt_values  TYPE zcl_enhfrmwrk_utils=>tt_enh_item,
          lt_values1 TYPE zcl_enhfrmwrk_utils=>tt_enh_item.

    "--Get the Additional fields from constant table for SO item
    SELECT *  FROM z_i_ca_parameter
      WHERE actioncode = @zcl_atg_otc_constants=>gc_so_item_display
        AND ricefid    = @zcl_atg_otc_constants=>gc_otc_e0011
        INTO TABLE @DATA(lt_cons).
    IF sy-subrc = 0.

      "Check Object ID is active or Inactive in Framework
      lt_values1 = VALUE #( ( enhid = zcl_atg_otc_constants=>gc_otc_e0011
                             flt1  = zcl_atg_otc_constants=>gc_ordertyp
                             fltv1 = is_salesdocument-salesdocumenttype ) ).


      DATA(lv_enh_sucess) =  zcl_enhfrmwrk_utils=>validate_input( EXPORTING
                                              im_enhid          = zcl_atg_otc_constants=>gc_otc_e0011
                                              im_para           = lt_values1
                                              iv_pk_fields      = '1'
                                              iv_return_results = abap_true
                                              IMPORTING
                                              et_values = lt_values ).

      LOOP AT lt_cons ASSIGNING FIELD-SYMBOL(<lf_cons>).
        ASSIGN  ct_field_properties[ field_name = <lf_cons>-propertyval1 ] TO FIELD-SYMBOL(<lf_field_pro>).
        IF sy-subrc = 0 AND <lf_field_pro> IS ASSIGNED.

          IF lv_enh_sucess IS NOT INITIAL AND lt_values IS NOT INITIAL.
            <lf_field_pro>-read_only = abap_true. " Display and make it non editable for ecom orders
          ELSE.
            <lf_field_pro>-invisible = abap_true. " Hide the fields for non ecom orders
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.


  METHOD del_hed_ecom_addi_fields.
    DATA :lt_values TYPE zcl_enhfrmwrk_utils=>tt_enh_item.

    ct_field_properties_out[] = it_field_properties_in[].
    IF ct_field_properties_out IS NOT INITIAL.

      "--Get the Additional fields from constant table for SO item
      SELECT *  FROM z_i_ca_parameter
        WHERE actioncode = @zcl_atg_otc_constants=>gc_del_hed_display
          AND ricefid    = @zcl_atg_otc_constants=>gc_otc_e0011
          INTO TABLE @DATA(lt_cons).
      IF sy-subrc = 0.

        "Check Object ID is active or Inactive in Framework
        lt_values = VALUE #( ( enhid = zcl_atg_otc_constants=>gc_otc_e0011
                               flt1  = zcl_atg_otc_constants=>gc_ordertyp
                               fltv1 = is_deliverydocument-deliverydocumenttype ) ).


        DATA(lv_enh_sucess) =  zcl_enhfrmwrk_utils=>validate_input( EXPORTING
                                                im_enhid          = zcl_atg_otc_constants=>gc_otc_e0011
                                                im_para           = lt_values
                                                iv_pk_fields      = '1'
                                                iv_return_results = abap_true
                                                IMPORTING
                                                et_values = lt_values ).

        LOOP AT lt_cons ASSIGNING FIELD-SYMBOL(<lf_cons>).

          ASSIGN  ct_field_properties_out[ field_name = <lf_cons>-propertyval1 ] TO FIELD-SYMBOL(<lf_field_pro>).
          IF sy-subrc = 0 AND <lf_field_pro> IS ASSIGNED.

            IF lv_enh_sucess IS NOT INITIAL AND lt_values IS NOT INITIAL.
              <lf_field_pro>-read_only = abap_true. " Display and make it non editable for ecom orders
            ELSE.
              <lf_field_pro>-invisible = abap_true. " Hide the fields for non ecom orders
            ENDIF.
          ENDIF.
        ENDLOOP.

      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD bill_item_ecom_addi_fields.

    DATA :lt_values TYPE zcl_enhfrmwrk_utils=>tt_enh_item.

    "--Get the Additional fields from constant table for SO item
    SELECT *  FROM z_i_ca_parameter
      WHERE actioncode = @zcl_atg_otc_constants=>gc_so_hed_display
        AND ricefid    = @zcl_atg_otc_constants=>gc_otc_e0011
        INTO TABLE @DATA(lt_cons).
    IF sy-subrc = 0.

      "Check Object ID is active or Inactive in Framework
      lt_values = VALUE #( ( enhid = zcl_atg_otc_constants=>gc_otc_e0011
                             flt1  = zcl_atg_otc_constants=>gc_ordertyp
                             fltv1 = is_salesdocument-salesdocumenttype ) ).


      DATA(lv_enh_sucess) =  zcl_enhfrmwrk_utils=>validate_input( EXPORTING
                                              im_enhid          = zcl_atg_otc_constants=>gc_otc_e0011
                                              im_para           = lt_values
                                              iv_pk_fields      = '1'
                                              iv_return_results = abap_true
                                              IMPORTING
                                              et_values = lt_values ).

      LOOP AT lt_cons ASSIGNING FIELD-SYMBOL(<lf_cons>).
        ASSIGN  ct_field_properties[ field_name = <lf_cons>-propertyval1 ] TO FIELD-SYMBOL(<lf_field_pro>).
        IF sy-subrc = 0 AND <lf_field_pro> IS ASSIGNED.

          IF lv_enh_sucess IS NOT INITIAL AND lt_values IS NOT INITIAL.
            <lf_field_pro>-read_only = abap_true. " Display and make it non editable for ecom orders
          ELSE.
            <lf_field_pro>-invisible = abap_true. " Hide the fields for non ecom orders
          ENDIF.
        ENDIF.
      ENDLOOP.

    ENDIF.
  ENDMETHOD.


  METHOD check_update_ecom_fields.

    DATA :lt_values TYPE zcl_enhfrmwrk_utils=>tt_enh_item.

    "  " Validate if the Enhancement Object ID is active in the framework
    DATA(lv_enh_sucess) = zcl_enhfrmwrk_utils=>validate_input( EXPORTING im_enhid = zcl_atg_otc_constants=>gc_otc_e0011 ).
    IF lv_enh_sucess = abap_true.

      "--Get the Additional fields from constant table for SO item
      SELECT *  FROM z_i_ca_parameter
        WHERE actioncode = @zcl_atg_otc_constants=>gc_check_auth
          AND ricefid    = @zcl_atg_otc_constants=>gc_otc_e0011
          INTO TABLE @DATA(lt_cons).
      IF sy-subrc = 0.

        " Check if user has change ('02') authorization on ZECOM_SO object
        AUTHORITY-CHECK OBJECT 'ZECOM_SO' ID 'ACTVT' FIELD '02'.
        IF sy-subrc NE 0.

          CASE iv_processing_mode. " Processing based on operation mode (Change/Create)

            WHEN zcl_atg_otc_constants=>gc_change.

              " Read existing sales order item values from CDS view
              SELECT * FROM i_salesdocumentitem " Dynamically need to check based on the constant table
                WHERE salesdocument = @is_salesdocument-salesdocument
                INTO TABLE @DATA(lt_vbap).
              IF sy-subrc = 0.

                LOOP AT it_salesdocumentitems ASSIGNING FIELD-SYMBOL(<lf_item>).        " Loop through each input item
                  LOOP AT lt_cons ASSIGNING FIELD-SYMBOL(<lf_cons>).                    "Get the field Name from constant table

                    ASSIGN COMPONENT <lf_cons>-propertyval1 OF STRUCTURE <lf_item> TO FIELD-SYMBOL(<lf_new_val>).
                    IF <lf_new_val> IS ASSIGNED AND <lf_new_val> IS NOT INITIAL.

                      " Dynamically assign existing field value
                      ASSIGN lt_vbap[ salesdocumentitem = <lf_item>-salesdocumentitem ] TO FIELD-SYMBOL(<lf_ext_vbap>).
                      IF <lf_ext_vbap> IS ASSIGNED AND <lf_ext_vbap> IS NOT INITIAL.

                        "Check value has been changed with this instance
                        ASSIGN COMPONENT <lf_cons>-propertyval1 OF STRUCTURE <lf_ext_vbap> TO FIELD-SYMBOL(<lf_exist_val>).
                        IF <lf_exist_val> IS ASSIGNED AND ( <lf_new_val> <> <lf_exist_val> ).

                          " If value has changed, raise an error message
                          APPEND VALUE #(  messagetype = zcl_atg_otc_constants=>gc_e messagetext = TEXT-001 ) TO ct_messages.
                        ENDIF.

                      ENDIF.
                    ENDIF.
                  ENDLOOP.
                ENDLOOP.
              ENDIF.

            WHEN zcl_atg_otc_constants=>gc_create.  " For CREATE mode, simply check if restricted fields have values

              LOOP AT it_salesdocumentitems ASSIGNING <lf_item>.
                LOOP AT lt_cons ASSIGNING <lf_cons>.
                  ASSIGN COMPONENT <lf_cons>-propertyval1 OF STRUCTURE <lf_item> TO <lf_new_val>.
                  IF <lf_new_val> IS ASSIGNED AND <lf_new_val> IS NOT INITIAL.
                    APPEND VALUE #(  messagetype = zcl_atg_otc_constants=>gc_e messagetext = TEXT-001 ) TO ct_messages.
                  ENDIF.
                ENDLOOP.
              ENDLOOP.
          ENDCASE.

        ENDIF. " Authorization check
      ENDIF. " Parameter table fetch
    ENDIF. " Enhancement validation


  ENDMETHOD.


  METHOD del_items_modify.
*------------------------------------------------------------------------
* Spec ID          : PTP_PTP-E0022
* Author           : Prasad Kolapalli - Rizing
* Func owner       : Yaqoob Mohamed Faizal
* Date             : 12-09-2025
* TR Number        : DS4K904491, DS4K901521
* Description      : Capture consignment vendor code in STO creation and use in enhancement to determine in OBD / PGI from STO
*------------------------------------------------------------------------

    IF is_deliverydocument_item_in-referencesddocument IS NOT INITIAL AND is_deliverydocument_item_in-referencesddocumentitem IS NOT INITIAL.

      SELECT SINGLE purchaseorder, purchaseorderitem, zz1_vendor_po_pdi FROM i_purchaseorderitemapi01"ekpo
        WHERE purchaseorder = @is_deliverydocument_item_in-referencesddocument AND
              purchaseorderitem = @is_deliverydocument_item_in-referencesddocumentitem
        INTO @DATA(ls_ekpo).

      IF sy-subrc EQ 0 AND ls_ekpo-zz1_vendor_po_pdi IS NOT INITIAL.
        cs_deliverydocument_item_out = is_deliverydocument_item_in.
        cs_deliverydocument_item_out-zz1_vendor_dli =   ls_ekpo-zz1_vendor_po_pdi.
      ENDIF.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
