CLASS lhc_Z_R_MDA_OUNASS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR z_r_mda_ounass RESULT result.

    METHODS CreateMat FOR MODIFY
      IMPORTING keys FOR ACTION z_r_mda_ounass~CreateMat RESULT result.

ENDCLASS.

CLASS lhc_Z_R_MDA_OUNASS IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD CreateMat.
*&---------------------------------------------------------------------*
*& Method CreateMat                                                    *
*&---------------------------------------------------------------------*
*& Title        :  Material master Inbound Integration from Ounass marketplace
*&                 (Vendor Portal) to S/4HANA
*& Item Ref     :  RICEF MDA-IB-I0016
*& Date         :  29/08/2025
*& Author       :  Shivam Singh / TM7080                               *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 29/08/2025   Shivam Singh  DS4K903769  Initial Development          *
*&---------------------------------------------------------------------*
    DATA lv_mda_ounass TYPE z_i_mda_ounass.
    DATA lt_attributes TYPE zif_mda_wrap_matcreateounass=>tt_attributes.
    DATA lt_locations  TYPE zif_mda_wrap_matcreateounass=>tt_locations.
    DATA lt_hts        TYPE zif_mda_wrap_matcreateounass=>tt_hts.
    DATA lt_suppsites  TYPE zif_mda_wrap_matcreateounass=>tt_suppsites.
    DATA lv_cr_number  TYPE zif_mda_wrap_matcreateounass=>ty_cr_nmr.
    DATA ls_err_msg    TYPE z_a_mda_ounasscreateresponse.


    DATA(lo_matcreateounass) = NEW ZCL_MDA_FACTORY_MATCREATOUNASS( ).

    TRY.
        DATA(ls_key) = VALUE #( keys[ 1 ] ).
        lv_mda_ounass = CORRESPONDING #( ls_key-%param ).
        lt_attributes = CORRESPONDING #( ls_key-%param-attributes ).
        lt_locations  = CORRESPONDING #( ls_key-%param-locations ).
        lt_hts        = CORRESPONDING #( ls_key-%param-hts ).
        lt_suppsites  = CORRESPONDING #( ls_key-%param-suppsite ).

        lo_matcreateounass->check_data(  )->create_change_material(
                                                EXPORTING
                                                 iv_data       = lv_mda_ounass
                                                 it_attributes = lt_attributes
                                                 it_location   = lt_locations
                                                 it_hts        = lt_hts
                                                 it_suppsites  = lt_suppsites
                                                IMPORTING
                                                 ev_cr_id      = DATA(lv_cr_id)
                                                 et_error_msg  = DATA(lt_error_msg)
                                              ).
*       Success when CR is returned
        IF lv_cr_id IS NOT INITIAL.
          lo_matcreateounass->check_data(  )->read_change_document(
                                               EXPORTING
                                                iv_cr_number      = lv_cr_id
                                                iv_mda_ounass     = lv_mda_ounass
                                                it_mda_attribute  = lt_attributes
                                                it_mda_hts        = lt_hts
                                                it_mda_location   = lt_locations
                                                it_mda_suppsite   = lt_suppsites
                                               IMPORTING
                                                ev_article_number = DATA(lv_article_number)
                                                ev_variant        = DATA(lv_variant_number)
                                                et_message        = lt_error_msg
                                             ).

"IF  lv_variant_number IS NOT INITIAL
"AND lv_mda_ounass-amendment_id IS INITIAL.
"        lo_matcreateounass->check_data(  )->UPDATE_VARIANT(
"                                                EXPORTING
"                                                 iv_data       = lv_mda_ounass
"                                                 iv_Variant    = lv_variant_number
"                                                 it_attributes = lt_attributes
"                                                 it_location   = lt_locations
"                                                 it_hts        = lt_hts
"                                                 it_suppsites  = lt_suppsites
"                                                IMPORTING
"                                                 ev_cr_id      = DATA(lv_cr_id_var)
"                                                 et_error_msg  = lt_error_msg
 "                                             ).
"ENDIF.

          ls_key-%param-product = lv_variant_number.
          DATA(lv_message) = 'Success'.
        ENDIF.

*       Error if CR is not returned
        IF lv_cr_id IS INITIAL.
          lv_message = 'Error'.
        ENDIF.

*For Create case fill response
        IF lv_mda_ounass-amendment_id IS INITIAL.
          APPEND VALUE #( %cid                   = ls_key-%cid
                          %param-ProductID       = ls_key-%param-product
                          %param-vpn             = ls_key-%param-vpn
                          %param-status          = lv_message
*                          %param-rms_item        = ls_key-%param-rms_item
                          %param-s4hana_item        = ls_key-%param-s4hana_item
                          %param-size_code       = ls_key-%param-size_code
                          %param-colour_code     = ls_key-%param-colour_code
*                          %param-rms_item_parent = ''
                          %param-s4hana_item_parent = ''
                          )
          TO result ASSIGNING FIELD-SYMBOL(<ls_result>).

*For Amendment case fill response
        ELSE.
          APPEND VALUE #( %cid                   = ls_key-%cid
                          %param-ProductID       = ls_key-%param-product
*                          %param-rms_item        = ls_key-%param-rms_item
                          %param-s4hana_item        = ls_key-%param-s4hana_item
                          %param-status          = lv_message
                          %param-amendment_id    = ls_key-%param-amendment_id
                      )
          TO result ASSIGNING <ls_result>.
        ENDIF.

*Fill all the error messages
        LOOP AT lt_error_msg ASSIGNING FIELD-SYMBOL(<ls_error_msg>).
          CLEAR ls_err_msg.
          ls_err_msg = CORRESPONDING #( <ls_error_msg> ).

          APPEND VALUE #( error_class       = ls_err_msg-error_class
                                                            error_code        = ls_err_msg-error_code
                                                            error_v1          = ls_err_msg-error_v1
                                                            error_v2          = ls_err_msg-error_v2
                                                            error_v3          = ls_err_msg-error_v3
                                                            error_v4          = ls_err_msg-error_v4
                                                            error_description = ls_err_msg-error_description
                                             ) to <ls_result>-%param-productdescerrors.
        ENDLOOP.

*In case No CR is returned and no Error messages returned. Fill Custom error
        IF lv_cr_id IS INITIAL AND lt_error_msg IS INITIAL.
          <ls_result>-%param-productdescerrors = VALUE #( ( error_code        = 'CR Not Created'
                                                            error_description = 'Posting Failed. CR and Article NOT created'
                                               ) ).
*          <ls_result>-%param-productpricedef = VALUE #( ( location_id = '103'
*                                                          action = 'Act'
*                                                          initial_price = 0
*                                                          currency_code = 'AED'
*                                                          supplier_site_id = 10000047
*                                                          effective_date = '9999-12-31'                                               ) ).
        ENDIF.

*Fill the Mapped table
        APPEND VALUE #( %cid     = ls_key-%cid
                         product = ls_key-%param-product )
        TO mapped-z_r_mda_ounass.

      CATCH cx_sy_itab_line_not_found.
        RETURN.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_R_MDA_OUNASS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z_R_MDA_OUNASS IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
