CLASS lhc_crmemorequeststatus DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR crmemorequeststatus RESULT result.

ENDCLASS.

CLASS lhc_crmemorequeststatus IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_crmemoreqstatus DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_crmemoreqstatus IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_crmemorequeststatus TYPE zcl_bp_otc_crmemorequeststatus=>gty_crmemorequeststatus.

    IF update-crmemorequeststatus IS NOT INITIAL.

      SELECT sddocument,
             sddocumentitem,
             sddocumentcategory,
             sddocumenttype,
             salesdocument,
             ecomorder,
             returnecomorder,
             shipmentid,
             deliverydocument,
             trackingnumber,
             tracklink,
             magentotracklink,
             magentoshiplink,
             pickupattempts,
             returncarrier,
             sddocumentrejectionstatus
        FROM z_c_otc_crmemorequeststatus
        FOR ALL ENTRIES IN @update-crmemorequeststatus
        WHERE sddocument = @update-crmemorequeststatus-sddocument
        AND sddocumentitem = @update-crmemorequeststatus-sddocumentitem
        INTO TABLE @DATA(lt_sddocument).

      IF sy-subrc <> 0 OR lt_sddocument[] IS INITIAL.
        RETURN.
      ENDIF.

      DATA(lo_calculator) = NEW zcl_otc_outbdel_calculate( ).
      DATA(lt_sddocument_tracking) = lt_sddocument[].
      DATA lt_requested_calc_elements TYPE lo_calculator->if_sadl_exit_calc_element_read~tt_elements.
      DATA ls_calc_element LIKE LINE OF lt_requested_calc_elements.

      ls_calc_element = 'MAGENTOSHIPLINK'.
      INSERT ls_calc_element INTO TABLE lt_requested_calc_elements.
      ls_calc_element = 'MAGENTOTRACKLINK'.
      INSERT ls_calc_element INTO TABLE lt_requested_calc_elements.
      ls_calc_element = 'TRACKLINK'.
      INSERT ls_calc_element INTO TABLE lt_requested_calc_elements.

*      APPEND 'MAGENTOSHIPLINK' TO lt_requested_calc_elements.
*      APPEND 'MAGENTOTRACKLINK' TO lt_requested_calc_elements.
*      APPEND 'TRACKLINK' TO lt_requested_calc_elements.

      TRY.
          CALL METHOD lo_calculator->if_sadl_exit_calc_element_read~calculate
            EXPORTING
              it_original_data           = lt_sddocument_tracking
              it_requested_calc_elements = lt_requested_calc_elements
            CHANGING
              ct_calculated_data         = lt_sddocument_tracking.
        CATCH cx_root INTO DATA(lx_calc).
          RETURN.
      ENDTRY.

      SELECT ms~objectkey, ms~messagetype, ms~creationdate, ms~creationtime
        FROM z_i_so_message_status AS ms
        INNER JOIN @lt_sddocument AS so ON ms~objectkey = so~salesdocument
        AND ms~application = 'V3'
        AND ( ms~messagetype = 'ZI05' OR ms~messagetype = 'ZI10' )
        AND ms~transmissionmedium = '1'
        AND ms~processingstatus = '1'
        INTO TABLE @DATA(lt_messagestat).

      IF sy-subrc = 0.
        SORT lt_messagestat DESCENDING BY creationdate creationtime.
        DELETE ADJACENT DUPLICATES FROM lt_messagestat COMPARING objectkey.
      ENDIF.

      LOOP AT update-crmemorequeststatus ASSIGNING FIELD-SYMBOL(<lf_crmemorequeststatus>).

        READ TABLE lt_sddocument INTO DATA(ls_sddocument)
            WITH KEY sddocument = <lf_crmemorequeststatus>-sddocument
                     sddocumentitem = <lf_crmemorequeststatus>-sddocumentitem.

        READ TABLE lt_messagestat INTO DATA(ls_messagedata)
            WITH KEY objectkey = ls_sddocument-salesdocument.

        READ TABLE lt_sddocument_tracking INTO DATA(ls_sddocument_tracking)
            WITH KEY deliverydocument = ls_sddocument-deliverydocument.

        DATA(lt_rejsddocument) = lt_sddocument.
        DELETE lt_rejsddocument WHERE sddocumentrejectionstatus EQ 'C'.

        APPEND VALUE #(
            sddocument         = <lf_crmemorequeststatus>-sddocument
            sddocumentitem     = <lf_crmemorequeststatus>-sddocumentitem
            sddocumentcategory = ls_sddocument-sddocumentcategory
            sddocumenttype     = ls_sddocument-sddocumenttype
            ecomorder          = ls_sddocument-ecomorder
            returnecomorder    = ls_sddocument-returnecomorder
            shipmentid         = ls_sddocument-shipmentid
            statuscode         = <lf_crmemorequeststatus>-statuscode
            trackingnumber     = ls_sddocument-trackingnumber
            tracklink          = COND #( WHEN <lf_crmemorequeststatus>-boundaryapp = 'MAGENTO' THEN ls_sddocument_tracking-magentotracklink ELSE ls_sddocument_tracking-tracklink )
            shiplink           = ls_sddocument_tracking-magentoshiplink
            taxdocument        = ls_messagedata-objectkey
            invoicetype        = COND #( WHEN ls_messagedata-messagetype EQ 'ZI05' OR ls_messagedata-messagetype EQ 'ZI10' THEN 'RCN' )
            pickupattempts     = ls_sddocument-pickupattempts
            returncarrier      = ls_sddocument-returncarrier
            shippingstatus     = COND #( WHEN lt_rejsddocument[] IS INITIAL THEN 'NOT_SHIPPED' ELSE 'SHIPPED' )
            eventtype          = <lf_crmemorequeststatus>-eventtype
            boundaryapp        = <lf_crmemorequeststatus>-boundaryapp
        ) TO lt_crmemorequeststatus.

      ENDLOOP.
    ENDIF.

    zcl_bp_otc_crmemorequeststatus=>raise_crmemoreqstatuschanged( it_event_info = lt_crmemorequeststatus ).
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_otc_crmemorequeststatus.
  PUBLIC SECTION.

    CLASS-METHODS:
      on_crmemorequeststatuschanged IMPORTING it_event_info TYPE zcl_bp_otc_crmemorequeststatus=>gty_crmemorequeststatus.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_crmemorequeststatuschanged.
    RAISE ENTITY EVENT z_r_otc_crmemorequeststatus~crmemorequeststatuschanged FROM it_event_info.
  ENDMETHOD.

ENDCLASS.
