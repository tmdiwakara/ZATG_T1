class ZEWM_UPD_IMAGE_URL definition
  public
  final
  create public .

public section.

  types:
    BEGIN OF gty_url,
           image_url TYPE string,
    end of gty_url .
  types:
    gtt_url TYPE STANDARD TABLE of gty_url .

  methods SEND_PRODUCT_PICKING
    importing
      value(IV_WHDELIV_NO) type Z_I_EWM_WHTASKS-WHO
      value(IV_PRODUCT_ID) type MATNR optional
    exporting
      !ET_IMAGE_URL type GTT_URL .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZEWM_UPD_IMAGE_URL IMPLEMENTATION.


METHOD send_product_picking.
*&---------------------------------------------------------------------*
*& Class Methods SEND_SOD_GAP.                                         *
*&---------------------------------------------------------------------*
*& Title        :  The method is defined to send Product Picking data
*& Item Ref     :  RICEF ATG-EWM-IB-I0053_1
*& Date         :  10/11/2025
*& Author       :  Sandeep / TM6702
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX                 *
*&---------------------------------------------------------------------*

  TYPES : BEGIN OF lty_fdoc,
            docid TYPE /scwm/de_docid,
          END OF lty_fdoc.

  TYPES : BEGIN OF lty_plant,
            plant TYPE werks_d,
          END OF lty_plant.

  TYPES: BEGIN OF lty_url,
           product_id TYPE zewm_imageapi_out_resstr-product_id,
           seqno      TYPE zewm_imageapi_out_imagest-sequence_number,
           image_url  TYPE string,
         END OF lty_url.

  TYPES: BEGIN OF lty_img_url,
           image_url TYPE string,
         END OF lty_img_url.

  DATA : ls_send_image  TYPE zewm_imageapi_out_mt,
         lt_product     TYPE zewm_imageapi_product_s_tab,
         ls_product     TYPE zewm_imageapi_product_s,
         lt_fdoc        TYPE TABLE OF lty_fdoc,
         ls_fdoc        TYPE lty_fdoc,
         lv_plant       TYPE werks_d,
         lt_plant       TYPE TABLE OF lty_plant,
         ls_plant       TYPE lty_plant,
         ls_receive_url TYPE zewm_imageapi_out_resmt,
         lt_rec_product TYPE zewm_imageapi_out_res_tab,
         lt_image_url   TYPE zewm_imageapi_out_ima_tab,
         lt_image       TYPE TABLE OF lty_url,
         ls_image       TYPE lty_url,
         ls_image_url   TYPE lty_img_url,
         lv_flag        TYPE abap_bool.

  CONSTANTS : lc_ricefid TYPE zca_param_ricefid VALUE 'EWM-IB-I0053-1',
              lc_brand   TYPE zewm_imageapi_product_s-brand VALUE 'HIP',
              lc_meinh   TYPE z_i_ptp_mean-meinh VALUE 'EA',
              lc_eantp   TYPE z_i_ptp_mean-eantp VALUE 'Z2',
              lc_hpean   TYPE z_i_ptp_mean-hpean VALUE 'X'.

  IF iv_whdeliv_no IS NOT INITIAL.

    "Fetch outbound delivery UUID
    SELECT FROM z_i_ewm_whtasks FIELDS rdocid,qdocid,who WHERE who = @iv_whdeliv_no INTO TABLE @DATA(lt_WHTASK).

    IF lt_whtask IS NOT INITIAL AND sy-subrc = 0.
      LOOP AT lt_whtask ASSIGNING FIELD-SYMBOL(<lf_whtask>).
        IF <lf_whtask>-Rdocid IS NOT INITIAL.
          ls_fdoc-docid = <lf_whtask>-Rdocid.
        ELSEIF <lf_whtask>-Qdocid IS NOT INITIAL.
          ls_fdoc-docid = <lf_whtask>-Qdocid.
        ENDIF.
        APPEND ls_fdoc TO lt_fdoc.
        CLEAR ls_fdoc.
      ENDLOOP.

      IF lt_fdoc IS NOT INITIAL.
        "Fetch Outbound delivery order and Order Type
        SELECT FROM Z_I_EWM_DelivHDR FIELDS docid,doctype FOR ALL ENTRIES IN @lt_fdoc
          WHERE docid = @lt_fdoc-docid INTO TABLE @DATA(lt_deliv_hdr). "#EC CI_NO_TRANSFORM


        IF lt_deliv_hdr IS NOT INITIAL AND sy-subrc = 0.
          "Fetch Outbound delivery order item and Order Type
          SELECT FROM z_i_tripsheet_dlvitm_det FIELDS docid,productno,entitled FOR ALL ENTRIES IN @lt_deliv_hdr
          WHERE docid = @lt_deliv_hdr-Docid INTO TABLE @DATA(lt_deliv_itm). "#EC CI_NO_TRANSFORM
        ENDIF.

        IF lt_deliv_itm IS NOT INITIAL AND sy-subrc = 0.
          SELECT FROM z_i_ptp_mean FIELDS product,meinh,productstandardid,eantp,hpean FOR ALL ENTRIES IN @lt_deliv_itm
            WHERE product = @lt_deliv_itm-Productno AND meinh = @lc_meinh
             AND  eantp   = @lc_eantp AND hpean = @lc_hpean
             INTO TABLE @DATA(lt_mean).             "#EC CI_CMPLX_WHERE
          IF sy-subrc = 0.
            "Fetch Country based on entitled to dispose field
            LOOP AT lt_deliv_itm ASSIGNING FIELD-SYMBOL(<lf_deliv_itm>).
              lv_plant = |{ <lf_deliv_itm>-Entitled ALPHA = OUT }|.
              ls_plant-plant = lv_plant.
              APPEND ls_plant TO lt_plant.
              CLEAR :ls_plant,lv_plant.
            ENDLOOP.
          ENDIF.

          IF lt_plant IS NOT INITIAL.
            SELECT FROM z_i_ewm_country FIELDS werks,land1 FOR ALL ENTRIES IN @lt_plant WHERE werks = @lt_plant-plant
              INTO TABLE @DATA(lt_country).
            IF sy-subrc = 0.
              lv_flag = 'X'.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

      "Fetch Brand info from ZCA_PARAMETER
      SELECT FROM z_i_ca_parameter
       FIELDS PropertyVal1
       WHERE ricefid = @lc_ricefid
*        WHERE ricefid = @ZCL_ATG_EWM_CONSTANT=>gc_ricefid_i0053
         INTO TABLE @DATA(lt_ord_type).
      IF sy-subrc = 0.
        lv_flag = 'X'.
      ENDIF.
    ENDIF.
  ENDIF.

  "send data to CPI
  LOOP AT lt_deliv_itm INTO DATA(ls_deliv_itm).
    "Brand
    READ TABLE lt_deliv_hdr INTO DATA(ls_deliv_hdr) WITH KEY docid = ls_deliv_itm-docid.
    IF sy-subrc = 0.
      DATA(lv_brand) = COND string( WHEN ls_deliv_hdr-Doctype = 'ZE01' THEN 'OUN'
                                    WHEN ls_deliv_hdr-Doctype = 'ZE02' THEN 'BLM'
                                    WHEN ls_deliv_hdr-Doctype = 'ZE03' THEN 'M&P'
                                    WHEN ls_deliv_hdr-Doctype = 'ZE04' THEN 'GAP'
                                    WHEN ls_deliv_hdr-Doctype = 'ZE05' THEN 'GMS'
                                    WHEN ls_deliv_hdr-Doctype = 'ZE06' THEN 'HIP' ).
      ls_product-brand = lv_brand.

      "Product
      IF ls_product-brand NE lc_brand.
        ls_product-product_id = ls_deliv_itm-Productno+0(18). "send other than Kiel's
      ENDIF.

      "UPC Number
      READ TABLE lt_mean INTO DATA(ls_mean) WITH KEY product = ls_deliv_itm-Productno.
      IF sy-subrc = 0 AND ls_product-brand = lc_brand. " Send only for Kiel's
        ls_product-upc_number = ls_mean-productstandardid.
        CONDENSE ls_product-upc_number.
      ENDIF.

      "Country
      lv_plant = |{ ls_deliv_itm-Entitled ALPHA = OUT }|.
      READ TABLE lt_country INTO DATA(ls_country) WITH KEY werks = lv_plant.
      IF sy-subrc = 0.
        ls_product-country = ls_country-Land1+0(2).
      ENDIF.

      APPEND ls_product TO lt_product.
      CLEAR : ls_product,lv_plant.
    ENDIF.
  ENDLOOP.

  IF lt_product IS NOT INITIAL.
    DELETE ADJACENT DUPLICATES FROM lt_product COMPARING ALL FIELDS.
    ls_send_image-zewm_imageapi_out_mt-product_images = lt_product.
  ENDIF.

  DATA lo_so_image TYPE REF TO zewm_co_zewm_imageapi_out.

  TRY.
      lo_so_image = NEW zewm_co_zewm_imageapi_out( ).
    CATCH cx_ai_system_fault INTO DATA(lx_cls_msg).
  ENDTRY.

  "Send product image data
  TRY.
      CALL METHOD lo_so_image->send_image
        EXPORTING
          output = ls_send_image
        IMPORTING
          input  = ls_receive_url.

    CATCH cx_ai_system_fault INTO DATA(lx_msg_simg).
  ENDTRY.

  "Response receive from CPI
  lt_rec_product = ls_receive_url-zewm_imageapi_out_resmt-product_images.
  IF lt_rec_product IS NOT INITIAL.
    LOOP AT lt_rec_product INTO DATA(ls_rec_product).
      lt_image_url = ls_rec_product-image_url.
      LOOP AT lt_image_url ASSIGNING FIELD-SYMBOL(<lf_image_url>).
        ls_image-product_id = |{ ls_rec_product-product_id ALPHA = IN }|.
        ls_image-seqno      = <lf_image_url>-sequence_number.
        ls_image-image_url  = <lf_image_url>-image_link.
        APPEND ls_image TO lt_image.
        CLEAR ls_image.
      ENDLOOP.
    ENDLOOP.
  ENDIF.

  IF iv_product_id IS NOT INITIAL AND lv_brand NE lc_brand.
    DELETE lt_image WHERE product_id NE iv_product_id.
  ENDIF.

  IF lt_image IS NOT INITIAL.
    LOOP AT lt_image ASSIGNING FIELD-SYMBOL(<lf_image>).
      ls_image_url-image_url = <lf_image>-image_url.
      APPEND ls_image_url TO et_image_url.
      CLEAR ls_image_url.
    ENDLOOP.
  ENDIF.

ENDMETHOD.
ENDCLASS.
