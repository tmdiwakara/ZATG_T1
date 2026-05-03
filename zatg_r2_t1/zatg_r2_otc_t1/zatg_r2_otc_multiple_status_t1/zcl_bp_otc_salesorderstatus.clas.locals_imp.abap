CLASS lhc_salesorderstatus DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR salesorderstatus RESULT result.

ENDCLASS.

CLASS lhc_salesorderstatus IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_salesorderstatus DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_salesorderstatus IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_salesorderstatus TYPE zcl_bp_otc_salesorderstatus=>gty_salesorderstatus.

    IF update-salesorderstatus IS NOT INITIAL.

      SELECT sddocument,
             sddocumentitem,
             sddocumentcategory,
             sddocumenttype,
             ecomorder,
             returnecomorder,
             shipmentid,
             deliverydocument,
             trackingnumber,
             tracklink,
             magentotracklink,
             magentoshiplink ,
             pickupattempts,
             returncarrier,
             sddocumentrejectionstatus
         FROM z_c_otc_salesorderstatus
         FOR ALL ENTRIES IN @update-salesorderstatus
         WHERE sddocument = @update-salesorderstatus-sddocument
         AND sddocumentitem = @update-salesorderstatus-sddocumentitem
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

      SELECT ms~objectkey, ms~messagetype, ms~creationdate, ms~creationtime, op~fidocnumber
         FROM z_i_so_message_status AS ms
         INNER JOIN @lt_sddocument AS so ON ms~objectkey = so~sddocument
         LEFT OUTER JOIN z_i_otc_ordpaymnt AS op ON op~salesorder = ms~objectkey
         AND ( ( so~sddocumentcategory = 'C' AND ms~application = 'V1' ) OR ( so~sddocumentcategory = 'H' AND ms~application = 'V3' ) )
         AND ms~transmissionmedium = '1'
         AND ms~processingstatus = '1'
         AND ( ( ms~messagetype = 'ZE01' OR ms~messagetype = 'ZE03' ) AND op~transcntype = 'CREATE' AND so~sddocumentcategory = 'C' )
         OR ( ( ms~messagetype = 'ZE02' OR ms~messagetype = 'ZE04' ) AND op~transcntype = 'CANCEL' AND so~sddocumentcategory = 'C' )
         OR ( ( ms~messagetype = 'ZI05' OR ms~messagetype = 'ZI10' ) AND so~sddocumentcategory = 'H' )
         INTO TABLE @DATA(lt_messagestat).

      IF sy-subrc = 0.
        SORT lt_messagestat DESCENDING BY creationdate creationtime.
        DELETE ADJACENT DUPLICATES FROM lt_messagestat COMPARING objectkey.
      ENDIF.

      LOOP AT update-salesorderstatus ASSIGNING FIELD-SYMBOL(<lf_salesorderstatus>).

        READ TABLE lt_sddocument INTO DATA(ls_sddocument)
            WITH KEY sddocument = <lf_salesorderstatus>-sddocument
                     sddocumentitem = <lf_salesorderstatus>-sddocumentitem.

        READ TABLE lt_messagestat INTO DATA(ls_messagedata)
            WITH KEY objectkey = <lf_salesorderstatus>-sddocument.

        READ TABLE lt_sddocument_tracking INTO DATA(ls_sddocument_tracking)
            WITH KEY deliverydocument = ls_sddocument-deliverydocument.

        DATA(lt_rejsddocument) = lt_sddocument.
        DELETE lt_rejsddocument WHERE sddocumentrejectionstatus EQ 'C'.

        APPEND VALUE #(
            sddocument         = <lf_salesorderstatus>-sddocument
            sddocumentitem     = <lf_salesorderstatus>-sddocumentitem
            sddocumentcategory = ls_sddocument-sddocumentcategory
            sddocumenttype     = ls_sddocument-sddocumenttype
            ecomorder          = ls_sddocument-ecomorder
            returnecomorder    = ls_sddocument-returnecomorder
            shipmentid         = ls_sddocument-shipmentid
            statuscode         = <lf_salesorderstatus>-statuscode
            trackingnumber     = ls_sddocument-trackingnumber
            tracklink          = COND #( WHEN <lf_salesorderstatus>-boundaryapp = 'MAGENTO' THEN ls_sddocument_tracking-magentotracklink ELSE ls_sddocument_tracking-tracklink )
            shiplink           = ls_sddocument_tracking-magentoshiplink
            taxdocument        = COND #( WHEN ls_sddocument-sddocumentcategory  = 'C' THEN ls_messagedata-fidocnumber
                      WHEN                    ls_sddocument-sddocumentcategory  = 'H' THEN ls_messagedata-objectkey )
            invoicetype        = COND #( WHEN ls_messagedata-messagetype EQ 'ZE01' OR ls_messagedata-messagetype EQ 'ZE03' THEN 'INV'
                      WHEN ls_messagedata-messagetype EQ 'ZE02' OR ls_messagedata-messagetype EQ 'ZE04' THEN 'CCN'
                      WHEN ls_messagedata-messagetype EQ 'ZI05' OR ls_messagedata-messagetype EQ 'ZI10' THEN 'RCN' )
            pickupattempts     = ls_sddocument-pickupattempts
            returncarrier      = ls_sddocument-returncarrier
            shippingstatus     = COND #( WHEN lt_rejsddocument[] IS INITIAL THEN 'NOT_SHIPPED' ELSE 'SHIPPED' )
            eventtype          = <lf_salesorderstatus>-eventtype
            boundaryapp        = <lf_salesorderstatus>-boundaryapp
        ) TO lt_salesorderstatus.

      ENDLOOP.
    ENDIF.

    zcl_bp_otc_salesorderstatus=>raise_salesorderstatuschanged( it_event_info = lt_salesorderstatus ).
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_event_handler DEFINITION FRIENDS zcl_bp_otc_salesorderstatus.
  PUBLIC SECTION.

    CLASS-METHODS:
      on_salesorderstatuschanged IMPORTING it_event_info TYPE zcl_bp_otc_salesorderstatus=>gty_salesorderstatus.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_salesorderstatuschanged.
    RAISE ENTITY EVENT z_r_otc_salesorderstatus~salesorderstatuschanged FROM it_event_info.
  ENDMETHOD.

ENDCLASS.
