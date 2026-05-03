CLASS lhc_return DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR return RESULT result.

ENDCLASS.

CLASS lhc_return IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_return DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_return IMPLEMENTATION.

  METHOD save_modified.

    CONSTANTS : lc_action      TYPE zca_actn_code VALUE 'ORDER_TYPE',
                lc_ricef       TYPE zca_param_ricefid VALUE 'OTC-OB-I0048',
                lc_magento_cmr TYPE zca_para_prop_name1 VALUE 'MAGENTO_CMR_ORDER_TYPE',
                lc_sfcc_cmr    TYPE zca_para_prop_name1 VALUE 'SFCC_CMR_ORDER_TYPE'.

    DATA : lv_app      TYPE c LENGTH 10.


    IF update-return IS  NOT INITIAL.

      READ TABLE update-return ASSIGNING FIELD-SYMBOL(<lf_return_magento>) INDEX 1.
      IF sy-subrc = 0.
        SELECT SINGLE salesdocumenttype, sddocumentcategory
         FROM  i_salesdocument
         WHERE salesdocument = @<lf_return_magento>-subsequentdocument
         INTO @DATA(ls_sd).

        SELECT  propname1 , propertyval1
                  FROM z_i_ca_parameter
                  WHERE actioncode = @lc_action
                   AND ricefid     = @lc_ricef
                   INTO TABLE @DATA(lt_param).

        DATA(lt_magento) = lt_param.
        DATA(lt_sfcc) = lt_param.
        DELETE lt_magento WHERE propname1 NE lc_magento_cmr.
        DELETE lt_sfcc WHERE propname1 NE lc_sfcc_cmr.

        READ TABLE lt_magento ASSIGNING FIELD-SYMBOL(<lf_magento>) WITH KEY propertyval1 = ls_sd-salesdocumenttype.
        IF sy-subrc = 0.
          lv_app = 'Magento'.
        ELSE.
          READ TABLE lt_sfcc ASSIGNING FIELD-SYMBOL(<lf_sfcc>) WITH KEY propertyval1 = ls_sd-salesdocumenttype.
          IF sy-subrc = 0.
            lv_app = 'SFCC'.
          ENDIF.

        ENDIF.

      ENDIF.
      LOOP AT update-return ASSIGNING FIELD-SYMBOL(<lf_return>).

        zcl_bp_r_otc_return=>raise_event(
                                        it_event_info = VALUE #( ( cmrno = <lf_return>-subsequentdocument
                                                           operation = 'Return'
                                                           app = lv_app
                                                           documentcategory = ls_sd-sddocumentcategory
                                                           doctype = ls_sd-salesdocumenttype

            ) ) ).



      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_r_otc_return.
  PUBLIC SECTION.

    CLASS-METHODS on_create_event
      IMPORTING it_create_event TYPE zcl_bp_r_otc_return=>gty_event_info.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_create_event.
    RAISE ENTITY EVENT z_r_otc_return~cmrcreate FROM it_create_event.
  ENDMETHOD.

ENDCLASS.
