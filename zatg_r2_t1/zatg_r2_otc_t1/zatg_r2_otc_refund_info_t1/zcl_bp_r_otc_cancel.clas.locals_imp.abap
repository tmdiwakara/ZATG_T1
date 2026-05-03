CLASS lhc_cancelsfcc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR cancelsfcc RESULT result.

ENDCLASS.

CLASS lhc_cancelsfcc IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_cancel DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_cancel IMPLEMENTATION.

  METHOD save_modified.

    DATA : lv_lineitem      TYPE string,
           lv_line_item_all TYPE string,
           lr_rej_reason    TYPE RANGE OF zca_param_prpv1,
           ls_lr_rej_reason LIKE LINE OF lr_rej_reason.

    CONSTANTS : lc_action_order_type TYPE zca_actn_code VALUE 'ORDER_TYPE',
                lc_action_cancel     TYPE zca_actn_code VALUE 'CANCEL',
                lc_ricef             TYPE zca_param_ricefid VALUE 'OTC-OB-I0048',
                lc_sfcc_cancel       TYPE zca_para_prop_name1 VALUE  'SFCC_CANCEL_ORDER_TYPE',
                lc_sfcc_rej_reason   TYPE zca_para_prop_name1 VALUE  'REJECTION_REASON'.

    IF update-cancelsfcc IS  NOT INITIAL.

      READ TABLE update-cancelsfcc ASSIGNING FIELD-SYMBOL(<lf_can>) INDEX 1.
      IF sy-subrc = 0.

        SELECT actioncode, propname1 , propertyval1
            FROM z_i_ca_parameter
               WHERE ( actioncode = @lc_action_order_type OR actioncode = @lc_action_cancel )
                    AND ricefid     = @lc_ricef
                    INTO TABLE @DATA(lt_param).

        DATA(lt_order_type) = lt_param.
        DELETE lt_order_type WHERE actioncode NE lc_action_order_type AND propname1  NE lc_sfcc_cancel.

         SELECT SINGLE salesdocumenttype
             FROM i_salesdocument
                WHERE salesdocument = @<lf_can>-sddocument
                    INTO @DATA(lv_sdtype).

         READ TABLE  lt_order_type ASSIGNING FIELD-SYMBOL(<lf_order_type>) WITH KEY    propertyval1 = lv_sdtype.
         if sy-subrc = 0.

        DATA(lt_rej_reason) = lt_param.
        DELETE lt_rej_reason WHERE actioncode NE lc_action_cancel AND propname1  NE lc_sfcc_rej_reason.

        LOOP AT lt_rej_reason ASSIGNING FIELD-SYMBOL(<lf_rej>).
          ls_lr_rej_reason-sign = 'I'.
          ls_lr_rej_reason-option = 'EQ'.
          ls_lr_rej_reason-low = <lf_rej>-propertyval1.
          APPEND ls_lr_rej_reason TO lr_rej_reason.
        ENDLOOP.



        SELECT a~changedocobjectclass,
               a~changedocobject,
               a~changedocument,
               a~creationdate,
               a~creationtime,
               a~changetransactioncode
             FROM z_i_changedocument AS a
               WHERE a~changedocobjectclass = 'VERKBELEG' AND
                     a~changedocobject      = @<lf_can>-sddocument AND
                     a~creationdate         = @sy-datum
                INTO TABLE @DATA(lt_changedoc).

        SORT lt_changedoc BY  creationtime DESCENDING.

        READ TABLE lt_changedoc ASSIGNING FIELD-SYMBOL(<lf_cdhdr>) INDEX 1.
        IF sy-subrc = 0.
          DATA(lv_cddoc) = <lf_cdhdr>-changedocument.
        ENDIF.

        SELECT  b~changedocdatabasetablefield ,
                b~changedoctablekey,
                b~changedocnewfieldvalue
            FROM z_i_changedocumentitem AS b
                WHERE b~changedocument              = @lv_cddoc AND
                      b~changedocdatabasetablefield = 'ABGRU' AND
                      b~changedocnewfieldvalue IN @lr_rej_reason
                    INTO TABLE @DATA(lt_cdpos).

        IF lt_cdpos IS NOT INITIAL.

          LOOP AT lt_cdpos ASSIGNING FIELD-SYMBOL(<lf_cdpos>).

            lv_lineitem =   substring( val = <lf_cdpos>-changedoctablekey
                                       off = ( strlen( <lf_cdpos>-changedoctablekey ) - 6 )
                                       len = 6 ).

            lv_lineitem =    |{  lv_lineitem ALPHA = OUT }|.
            CONCATENATE lv_line_item_all lv_lineitem  INTO lv_line_item_all SEPARATED BY ','.
            CONDENSE lv_line_item_all NO-GAPS.
            SHIFT lv_line_item_all LEFT DELETING LEADING ','.

          ENDLOOP.

        ENDIF.



      IF lv_line_item_all IS NOT INITIAL.

        LOOP AT update-cancelsfcc ASSIGNING FIELD-SYMBOL(<lf_cancel>).

          zcl_bp_r_otc_cancel=>raise_event( it_event_info = VALUE #( ( orderno = <lf_cancel>-sddocument
                                            operation = 'CANCEL'
                                            app = 'SFCC'
                                            doctype = lv_sdtype
                                            lineitems = lv_line_item_all   ) ) ).
        ENDLOOP.
      ENDIF.
     ENDIF.
    ENDIF.
   ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_otc_return.
  PUBLIC SECTION.

    CLASS-METHODS on_create_event
      IMPORTING it_create_event TYPE zcl_bp_r_otc_cancel=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create_event.
    RAISE ENTITY EVENT z_r_otc_cancel~ordercancel FROM it_create_event.
  ENDMETHOD.

ENDCLASS.
