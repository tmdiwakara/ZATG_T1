*&---------------------------------------------------------------------*
*& Enhancement OTC-IB-I0008                                            *
*&---------------------------------------------------------------------*
*& Title        : Behavior implementation for Custom API call for
*&                header partner address update in customer return order
*& Item Ref     :  OTC-IB-I0008/DS4K902376
*& Date         :  07/09/2025
*& Author       :  Rishabh Agarwal/TM6751
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*

CLASS lhc_partneraddress DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR partneraddress RESULT result.

ENDCLASS.

CLASS lhc_partneraddress IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_parnr_addrs_upd DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_parnr_addrs_upd IMPLEMENTATION.

  METHOD save_modified.

    DATA: lt_partnerchanges   TYPE zif_ca_wrap_bapi_salesordr_chg=>_bapiparnrc,
          lt_partneraddresses TYPE zif_ca_wrap_bapi_salesordr_chg=>_bapiaddr1,
          lt_order_item_in    TYPE zif_ca_wrap_bapi_salesordr_chg=>_bapisditm,
          lt_order_item_inx   TYPE zif_ca_wrap_bapi_salesordr_chg=>_bapisditmx,
          lt_return           TYPE zif_ca_wrap_bapi_salesordr_chg=>_bapiret2,
          lv_partn_role       TYPE c LENGTH 2.

    " getting the data from CPI
    DATA(lt_data) = create-partneraddress.

    IF lt_data[ 1 ]-cancelflag IS INITIAL.

      IF lt_data IS NOT INITIAL.
        DATA(lv_addr_link) = VALUE i(  ).
        lv_addr_link = 1.
        " Looping in case multiple partner function update is required
        LOOP AT lt_data ASSIGNING FIELD-SYMBOL(<lf_data>).

          "Partner function conversion
          IF <lf_data>-partnerfunction = zcl_atg_otc_constants=>gc_otc_shiptosrc.
            lv_partn_role = zcl_atg_otc_constants=>gc_otc_shiptos4.
          ELSEIF <lf_data>-partnerfunction = zcl_atg_otc_constants=>gc_otc_soldtosrc.
            lv_partn_role = zcl_atg_otc_constants=>gc_otc_soldtos4.
          ELSEIF <lf_data>-partnerfunction = zcl_atg_otc_constants=>gc_otc_paytosrc.
            lv_partn_role = zcl_atg_otc_constants=>gc_otc_paytos4.
          ENDIF.

          "Splitting the Addressee full name into 2 part if length is more than 40
          IF <lf_data>-addresseefullname IS NOT INITIAL.
            DATA(lv_len) = strlen( <lf_data>-addresseefullname ).
            IF lv_len GT 40.
              zcl_ca_wrap_factory_word_wrap=>create_instance(  )->text_split(
                EXPORTING
                  iv_textline  = <lf_data>-addresseefullname
                  iv_outputlen = 40
               IMPORTING
                  et_outlines  = DATA(lt_lines)
              ).
            ELSE.
              APPEND <lf_data>-addresseefullname TO lt_lines .
            ENDIF.
            CLEAR lv_len.
          ENDIF.

          "Passing the append structure value
          APPEND VALUE #( document   = <lf_data>-salesdocument
                          updateflag = zcl_atg_otc_constants=>gc_otc_updateflag
                          partn_role = lv_partn_role
                          p_numb_old = CONV #( |{ <lf_data>-customer ALPHA = IN }| )
                          p_numb_new = CONV #( |{ <lf_data>-customer ALPHA = IN }| )
                          addr_link  = lv_addr_link ) TO lt_partnerchanges.

          APPEND VALUE #( name_3     = <lf_data>-organizationname3
                          name_4     = <lf_data>-organizationname4
                          name       = <lf_data>-organizationname1"VALUE #( lt_lines[ 1 ] OPTIONAL )
                          name_2     = <lf_data>-organizationname2"VALUE #( lt_lines[ 2 ] OPTIONAL )
                          e_mail     = <lf_data>-emailaddress
                          city       = <lf_data>-cityname
                          country    = <lf_data>-country
                          district   = <lf_data>-districtname
                          region     = <lf_data>-region
                          street     = <lf_data>-streetname
                          tel1_numbr = <lf_data>-phonenumber
                          str_suppl1 = <lf_data>-streetprefixname1
                          str_suppl2 = <lf_data>-streetprefixname2
                          str_suppl3 = <lf_data>-streetsuffixname1
                          location   = <lf_data>-streetsuffixname2
                          postl_cod1 = <lf_data>-postalcode
                          langu      = zcl_atg_otc_constants=>gc_otc_langu
                          addr_no    = lv_addr_link ) TO lt_partneraddresses.

          lv_addr_link += 1.
        ENDLOOP.

        "calling the factory wrapper for updating the value
        zcl_ca_fact_bapi_salesord_chg=>create_instance(  )->bapi_salesorder_change(
         EXPORTING
           order_header_inx      = VALUE zif_ca_wrap_bapi_salesordr_chg=>bapisdh1x( updateflag = zcl_atg_otc_constants=>gc_otc_updateflag )
           salesdocument         = <lf_data>-salesdocument
         CHANGING
           partneraddresses      = lt_partneraddresses
           partnerchanges        = lt_partnerchanges
           return                = lt_return
         ).

        CLEAR: lv_partn_role, lt_partnerchanges, lt_partneraddresses, lt_lines, lt_return.

      ENDIF.
    ELSE.

      DATA(lv_custref) = VALUE #( lt_data[ 1 ]-salesdocument  ).

      SELECT SINGLE FROM i_salesdocument FIELDS salesdocument
        WHERE purchaseorderbycustomer = @lv_custref
        INTO @DATA(lv_returnorder).
      IF lv_returnorder IS NOT INITIAL.
        SELECT FROM i_salesdocumentitem FIELDS salesdocument, salesdocumentitem
          WHERE salesdocument = @lv_returnorder
          INTO TABLE @DATA(lt_returnorder).
        IF lt_returnorder IS INITIAL.
          lv_returnorder = ''.
        ENDIF.
      ENDIF.

      IF lt_returnorder IS NOT INITIAL.
        LOOP AT lt_returnorder ASSIGNING FIELD-SYMBOL(<lf_retord>).

          APPEND VALUE #( itm_number = <lf_retord>-salesdocumentitem
                          reason_rej =  lt_data[ 1 ]-reasonforrejection ) TO lt_order_item_in.

          APPEND VALUE #( itm_number = <lf_retord>-salesdocumentitem
                          reason_rej =  abap_true
                          updateflag =  abap_true )  TO lt_order_item_inx.

        ENDLOOP.
        "calling the factory wrapper for updating the value
        zcl_ca_fact_bapi_salesord_chg=>create_instance(  )->bapi_salesorder_change(
         EXPORTING
           order_header_inx      = VALUE zif_ca_wrap_bapi_salesordr_chg=>bapisdh1x( updateflag = zcl_atg_otc_constants=>gc_otc_updateflag )
           salesdocument         = lv_returnorder
         CHANGING
           order_item_in         = lt_order_item_in
           order_item_inx        = lt_order_item_inx
           return                = lt_return
         ).
        IF lt_return IS NOT INITIAL.
          IF line_exists( lt_return[ type = 'E' ] ).
            reported-partneraddress = VALUE #( FOR ls_return IN lt_return WHERE (  type = 'E' )
                             (  %msg  = new_message_with_text(
                                          severity = if_abap_behv_message=>severity-error
                                          text     = ls_return-message
                                        ) ) ).
          ELSEIF line_exists( lt_return[ type = 'S' ] ).
            reported-partneraddress = VALUE #( FOR ls_return IN lt_return WHERE (  type = 'S' )
                             (  %msg  = new_message_with_text(
                                          severity = if_abap_behv_message=>severity-success
                                          text     = ls_return-message
                                        ) ) ).

          ENDIF.
        ENDIF.
      ENDIF.

      CLEAR : lt_order_item_in, lt_order_item_inx, lt_return, lv_returnorder.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
