CLASS lhc_z_r_otc_war_cert_vers DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_otc_war_cert_vers RESULT result.
    METHODS createwarrantycertficate FOR MODIFY
      IMPORTING keys FOR ACTION z_r_otc_war_cert_vers~createwarrantycertficate RESULT result.
*    METHODS earlynumbering_create FOR NUMBERING
*      IMPORTING entities FOR CREATE z_r_otc_war_cert_vers.

    METHODS myaction FOR MODIFY
      IMPORTING keys FOR ACTION z_r_otc_war_cert_vers~myaction.
*    METHODS earlynumbering_create FOR NUMBERING
*      IMPORTING entities FOR CREATE z_r_otc_war_cert_vers.
*
*    METHODS earlynumbering_cba_item FOR NUMBERING
*      IMPORTING entities FOR CREATE z_r_otc_war_cert_vers\_item.

*    METHODS CreateWarrantyCertficate FOR MODIFY
*      IMPORTING keys FOR ACTION z_r_otc_war_cert_vers~CreateWarrantyCertficate.
    METHODS add_lead_zeroes IMPORTING iv_value         TYPE vbeln
                            RETURNING VALUE(rv_result) TYPE vbeln.

ENDCLASS.

CLASS lhc_z_r_otc_war_cert_vers IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD createwarrantycertficate.
    TYPES: BEGIN OF lty_otcvbeln,
             delno TYPE vbeln,
           END OF lty_otcvbeln.
    DATA lt_delvnum_list TYPE TABLE OF lty_otcvbeln.
    DATA lt_delv_range TYPE RANGE OF vbeln.
    DATA lv_exist_cert_no TYPE zwarranty_header-wcert_no.
    DATA lv_exist_ver_no TYPE zwarranty_header-version.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).

      IF <lf_key>-%param-deliverylist IS NOT INITIAL.
        SPLIT <lf_key>-%param-deliverylist AT ' , ' INTO TABLE lt_delvnum_list.

        SORT lt_delvnum_list DESCENDING BY delno .
        DELETE ADJACENT DUPLICATES FROM lt_delvnum_list.


        lt_delv_range = VALUE #( FOR ls_single IN lt_delvnum_list ( low = |{ ls_single-delno WIDTH = 10 ALIGN = RIGHT PAD = '0' }| option = 'EQ' sign = 'I' ) ).

        SELECT wcertno,version, COUNT( delno ) AS delvcount FROM z_r_otc_war_cert_head WHERE delno IN @lt_delv_range  GROUP BY wcertno,version ORDER BY wcertno,version DESCENDING INTO TABLE @DATA(lt_found).

        IF sy-subrc = 0.
          DATA(ls_alldeliverieshavesamecert) = abap_false.
          LOOP AT lt_found INTO DATA(ls_group).
            IF ls_group-delvcount EQ lines( lt_delvnum_list ).
              ls_alldeliverieshavesamecert = abap_true.
              lv_exist_ver_no = ls_group-version.
              lv_exist_cert_no = ls_group-wcertno.
            ENDIF.
          ENDLOOP.


          IF ls_alldeliverieshavesamecert = abap_false AND lt_found IS NOT INITIAL.
            reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-002 }| )  ) ).
            failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
            RETURN.
          ENDIF.

          IF <lf_key>-%param-version EQ 'GET'.
            IF ls_alldeliverieshavesamecert = abap_true .
              result = VALUE #( ( %cid = <lf_key>-%cid %param-version = lt_found[ 1 ]-version ) ).
              RETURN.
            ENDIF.
          ENDIF.
          "RETURN.

        ENDIF.

        IF <lf_key>-%param-version EQ 'GET'.
          IF ls_alldeliverieshavesamecert = abap_false .
            result = VALUE #( ( %cid = <lf_key>-%cid %param-version = '' ) ).
            RETURN.
          ENDIF.
        ENDIF.

*        IF lines( lt_found ) NE  lines( lt_delvnum_list ).
*          failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
*          CLEAR lt_delvnum_list.
*          lt_delvnum_list = CORRESPONDING #( lt_found ).
*          CONCATENATE LINES OF lt_delvnum_list INTO DATA(ls_concat_result) SEPARATED BY ' , '.
*          reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |Certfificate Already Existing for - { ls_concat_result }| )  ) ).
*          RETURN.
*
*        ENDIF.
*        failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
*        CLEAR lt_delvnum_list.
*        lt_delvnum_list = CORRESPONDING #( lt_found ).
*        CONCATENATE LINES OF lt_delvnum_list INTO DATA(ls_concat_result) SEPARATED BY ' , '.
*        reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |Certfificate Already Existing for - { ls_concat_result }| )  ) ).
*        RETURN.
*          ENDIF.
        "SELECT PrecedingDocument , SubsequentDocument FROM I_SDDocumentMultiLevelProcFlow WHERE PrecedingDocument IN @lt_delv_range AND SubsequentDocument <> ''  INTO TABLE @DATA(lt_followup_docs).
        SELECT deliverydocument, invoicedocument FROM z_i_otc_del_followup_doc WHERE deliverydocument IN @lt_delv_range AND invoicedocument <> '' INTO TABLE @DATA(lt_followup_docs).


        IF sy-subrc <> 0.
          reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-000 }| )  ) ).
          failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
        ELSE.

          SELECT invoicedocument FROM @lt_followup_docs AS followupdocs WHERE deliverydocument NOT IN @lt_delv_range INTO TABLE @lt_followup_docs.

          IF sy-subrc = 0.
            reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-000 }| )  ) ).
            failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
          ENDIF.
        ENDIF.

      ELSE.
        reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-005 }| )  ) ).
        failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).

      ENDIF.
    ENDLOOP.

    DATA lv_new_cert_no TYPE zwarranty_header-wcert_no.
    DATA lv_new_ver_no TYPE zwarranty_header-version.
    FINAL(lv_time) = cl_abap_context_info=>get_system_time(  ).
    FINAL(lv_date) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_int) = 0.

    SELECT MAX( wcertno ) FROM z_r_otc_war_cert_head INTO @DATA(ls_max_wcertno).
    IF sy-subrc EQ 0.
      IF ls_max_wcertno IS NOT INITIAL.

        lv_int = ls_max_wcertno+5.
        lv_int = lv_int + 1.
        lv_new_cert_no = |{ ls_max_wcertno+0(4) }-{ lv_int WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
      ELSE.
        lv_new_cert_no = |{ lv_date+0(4) }-{ 1 WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.

      ENDIF.

    ENDIF..



    IF lv_exist_ver_no IS NOT INITIAL AND lv_exist_cert_no IS NOT INITIAL.
      lv_int = lv_exist_cert_no+5.
      lv_int = lv_int + 1.
      lv_new_cert_no = lv_exist_cert_no.
      lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.

    ENDIF.

    MODIFY ENTITIES OF z_r_otc_war_cert_head
    ENTITY warrantyheader
    CREATE
    AUTO FILL CID
    FIELDS ( wcertno version delno )
    WITH VALUE #( FOR lv_del_no IN lt_delvnum_list ( wcertno = lv_new_cert_no version = lv_new_ver_no delno = lv_del_no ) )
    MAPPED FINAL(lt_mapped_p)
    REPORTED FINAL(ls_reported_p)
    FAILED FINAL(ls_failed_p).



    SELECT *
    FROM i_deliverydocumentitem
    WHERE deliverydocument IN @lt_delv_range
    ORDER BY deliverydocument,deliverydocument
    DESCENDING INTO TABLE @DATA(lt_del_items).


    DATA(lv_item_count) = 0.

    MODIFY ENTITIES OF z_r_otc_war_cert_item
    ENTITY warrantyitem
    CREATE
    AUTO FILL CID
    FIELDS ( wcertno version delno item delitemno )
    WITH
    VALUE #( FOR ls_del_item IN lt_del_items INDEX INTO lv_rowid ( wcertno = lv_new_cert_no version = lv_new_ver_no delno = ls_del_item-deliverydocument item = lv_rowid delitemno = ls_del_item-deliverydocumentitem  ) )
    MAPPED FINAL(lt_mapped_c)
    REPORTED FINAL(ls_reported_c)
    FAILED FINAL(ls_failed_c).

    IF ls_failed_c-warrantyitem IS NOT INITIAL AND ls_failed_p IS NOT INITIAL.
      reported-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-001 }| )  ) ).
      failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
    ENDIF.
    IF lt_mapped_c-warrantyitem IS NOT INITIAL AND lt_mapped_p IS NOT INITIAL.
      result = VALUE #( ( %cid = <lf_key>-%cid %param-version = lt_mapped_p-warrantyheader[ 1 ]-version  %param-wcertno = lt_mapped_p-warrantyheader[ 1 ]-wcertno ) ).
      RETURN.
    ENDIF.

*  MODIFY ENTITIES OF z_r_otc_war_cert_head IN LOCAL MODE
*  ENTITY WarrantyHeader
*  UPDATE
*  FIELDS ( wcertno )
*  WITH VALUE

  ENDMETHOD.

  METHOD add_lead_zeroes.
    "UNPACK iv_value TO rv_result.
  ENDMETHOD.


*  METHOD earlynumbering_create.
*
*    TYPES: BEGIN OF zotcvbeln_s,
*             delno TYPE vbeln,
*           END OF zotcvbeln_s.
*    DATA ls_max_wcertno TYPE zwarranty_header-wcert_no.
*    DATA lv_new_cert_no TYPE zwarranty_header-wcert_no.
*    DATA lv_new_ver_no TYPE zwarranty_header-version.
*    FINAL(lv_time) = cl_abap_context_info=>get_system_time(  ).
*    FINAL(lv_date) = cl_abap_context_info=>get_system_date( ).
*    DATA(lv_int) = 0.
*
*    DATA lt_delvnum_list TYPE TABLE OF zotcvbeln_s.
*    DATA lt_delv_range TYPE RANGE OF vbeln.
*    DATA lv_exist_cert_no TYPE zwarranty_header-wcert_no.
*    DATA lv_exist_ver_no TYPE zwarranty_header-version.
*
*
*
*    LOOP AT entities  INTO DATA(ls_entity).
*
*      READ ENTITIES OF z_r_otc_war_cert_vers
*      IN LOCAL MODE
*      ENTITY z_r_otc_war_cert_vers
*      BY \_item
*      ALL FIELDS WITH
*      VALUE #( (  %key = ls_entity-%key ) )
*      RESULT FINAL(lt_result).
*
*      lt_delvnum_list = CORRESPONDING #( lt_result ).
*
*      lt_delv_range = VALUE #( FOR ls_single IN lt_result ( low = |{ ls_single-delno_2 WIDTH = 10 ALIGN = RIGHT PAD = '0' }| option = 'EQ' sign = 'I' ) ).
*
*      DELETE ADJACENT DUPLICATES FROM lt_delvnum_list.
*
*      """"""""""""""""""""""""""""""""""""""""""""""""""""
*      SELECT wcertno,version, COUNT( delno ) AS delvcount
*      FROM z_r_otc_war_cert_head
*      WHERE delno IN @lt_delv_range
*      GROUP BY wcertno,version
*      ORDER BY wcertno,version DESCENDING
*      INTO TABLE @DATA(lt_found).
*
*      IF sy-subrc EQ 0 .
*        ls_max_wcertno = lt_found[ 1 ]-wcertno.
*      ELSE.
*        SELECT MAX( wcertno ) FROM z_r_otc_war_cert_head INTO @ls_max_wcertno.
*      ENDIF.
*
*      IF ls_max_wcertno IS NOT INITIAL.
*
*        lv_int = ls_max_wcertno+5.
*        lv_int = lv_int + 1.
*        lv_new_cert_no = |{ ls_max_wcertno+0(4) }-{ lv_int WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
*        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
*      ELSE.
*        lv_new_cert_no = |{ lv_date+0(4) }-{ 1 WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
*        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
*
*      ENDIF.
*
**       mapped-z_r_otc_war_cert_vers = value #( ( %cid = ls_entity-%cid
**      wcertno = 'xx' version = 'xx'
**      ) ).
*            mapped-z_r_otc_war_cert_vers = value #( ( %cid = ls_entity-%cid
*            wcertno = lv_new_cert_no version = lv_new_ver_no
*            ) ).
**      mapped-z_i_otc_war_cert_item_vers = VALUE #( (  %cid = ls_entity-%cid
**      wcertno = lv_new_cert_no version = lv_new_ver_no ) ).
*
*    ENDLOOP.
*
*
*  ENDMETHOD.

  METHOD myaction.
  ENDMETHOD.


*  METHOD earlynumbering_cba_item.
**    DATA lv_new_cert_no TYPE zwarranty_header-wcert_no.
**    DATA lv_new_ver_no TYPE zwarranty_header-version.
**    FINAL(lv_time) = cl_abap_context_info=>get_system_time(  ).
**    FINAL(lv_date) = cl_abap_context_info=>get_system_date( ).
**    DATA(lv_int) = 0.
*
*    LOOP AT entities[ 1 ]-%target  INTO DATA(ls_entity).
**      SELECT MAX( wcertno ) FROM z_r_otc_war_cert_head INTO @DATA(ls_max_wcertno).
**
**      IF sy-subrc EQ 0.
**        IF ls_max_wcertno IS NOT INITIAL.
**
**          lv_int = ls_max_wcertno+5.
**          lv_int = lv_int + 1.
**          lv_new_cert_no = |{ ls_max_wcertno+0(4) }-{ lv_int WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
**          lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
**        ELSE.
**          lv_new_cert_no = |{ lv_date+0(4) }-{ 1 WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
**          lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
**
***          ls_entity-%target[ 1 ]-wcertno = lv_new_cert_no.
***          ls_entity-%target[ 1 ]-version = lv_new_ver_no.
**
**        ENDIF.
**
**      ENDIF..
*      "mapped-z_r_otc_war_cert_vers = VALUE #( ( %cid = ls_entity-%cid_ref wcertno = lv_new_cert_no version = lv_new_ver_no ) ).
*      DATA(ls_target) = ls_entity.
*      ls_target-delno = ls_target-delno_2.
*      ls_target-item = 1.
*
*      APPEND CORRESPONDING #( ls_target ) TO mapped-z_i_otc_war_cert_item_vers.
*
**      mapped-z_i_otc_war_cert_item_vers = VALUE #( ( lt_target
**
**      "%cid = ls_entity-%cid_ref
**       ) ).
*    ENDLOOP.
*  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_war_cert_vers DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.


CLASS lsc_z_r_otc_war_cert_vers IMPLEMENTATION.

  METHOD save_modified.
    DATA lt_updateheader TYPE TABLE FOR UPDATE z_r_otc_war_cert_head  .
    DATA ls_updateheader LIKE LINE OF lt_updateheader .
    DATA lt_header   TYPE TABLE OF zwarranty_header.
    DATA ls_dbheader_line LIKE LINE OF  lt_header.
    DATA lt_updateitem TYPE TABLE FOR UPDATE z_r_otc_war_cert_item  .
    DATA ls_updateitem LIKE LINE OF lt_updateitem.
    DATA lt_item   TYPE TABLE OF zwarranty_item.
    DATA ls_dbitem_line LIKE LINE OF lt_item.
*
*    IF create-z_r_otc_war_cert_vers IS NOT INITIAL.
*
*      LOOP AT create-z_r_otc_war_cert_vers INTO DATA(ls_warr_version).
*        ls_updateheader = CORRESPONDING #( ls_warr_version ).
*        ls_updateheader-WcertNo = 'XXXX'.
*        ls_updateheader-Version = '1'.
*        ls_updateheader-DelNo = '0080000007'.
*        ls_dbheader_line = CORRESPONDING #( ls_updateheader MAPPING FROM ENTITY ).
*
*        INSERT INTO zwarranty_header VALUES @ls_dbheader_line.
*
*        ls_updateitem = CORRESPONDING #( ls_warr_version ).
*        ls_updateitem-WcertNo = 'XXXX'.
*        ls_updateitem-Version = '1'.
*        ls_updateitem-DelNo = '0080000007'.
*        ls_updateitem-Item = '1'.
*        ls_updateitem-DelItemNo = '000010'.
*        ls_dbitem_line = CORRESPONDING #( ls_updateitem MAPPING FROM ENTITY ).
*
*        INSERT INTO zwarranty_item VALUES @ls_dbitem_line.
*        ls_updateitem = CORRESPONDING #( ls_warr_version ).
*        ls_updateitem-WcertNo = 'XXXX'.
*        ls_updateitem-Version = '1'.
*        ls_updateitem-DelNo = '0080000007'.
*        ls_updateitem-Item = '2'.
*        ls_updateitem-DelItemNo = '000020'.
*        ls_dbitem_line = CORRESPONDING #( ls_updateitem MAPPING FROM ENTITY ).
*
*        INSERT INTO zwarranty_item VALUES @ls_dbitem_line.
**
**
**    READ ENTITIES OF Z_R_OTC_WAR_CERT_HEAD
**    ENTITY WarrantyHeader
**    ALL FIELDS WITH value #( ( %key = ls_warr_version-%key ) )
**    RESULT DATA(ls_result).
**
**        MODIFY ENTITIES OF Z_R_OTC_WAR_CERT_HEAD
**        ENTITY WarrantyHeader
**        CREATE SET FIELDS
**        AUTO FILL CID
**        WITH VALUE #( ( %data = VALUE #( WcertNo = '1' Version = '1' DelNo = '1' ) ) )
**        REPORTED FINAL(ls_failed).
**
**        MODIFY ENTITIES OF z_r_otc_war_cert_item
**        ENTITY WarrantyItem
**        CREATE SET FIELDS
**        AUTO FILL CID
**        WITH VALUE #( ( %data = VALUE #( WcertNo = '1' Version = '1' DelNo = '1' DelItemNo = '1' Item = '1') ) )
**        REPORTED FINAL(ls_failed2).
*      ENDLOOP.
*
*      LOOP AT create-z_i_otc_war_cert_item_vers INTO DATA(ls_warr_item_v).
**    data ls_updateitem TYPE z_r_otc_war_cert_item.
**    DATA ls_updateitem   TYPE TABLE OF zwarranty_item.
**    data ls_dbitem_line like LINE OF  ls_updateitem.
**
**    ls_updateitem = CORRESPONDING #( ls_warr_item_v ).
**    ls_dbitem_line = CORRESPONDING #( ls_updateitem MAPPING FROM ENTITY ).
**
**    insert INTO zwarranty_item VALUES @ls_dbitem_line.
*      ENDLOOP.
*
*    ENDIF.
    IF create-z_r_otc_war_cert_vers IS NOT INITIAL.
      TYPES: BEGIN OF zotcvbeln_s,
               delno TYPE vbeln,
             END OF zotcvbeln_s.
      DATA lt_delvnum_list TYPE TABLE OF zotcvbeln_s.
      DATA lt_delv_range TYPE RANGE OF vbeln.
      DATA lv_exist_cert_no TYPE zwarranty_header-wcert_no.
      DATA lv_exist_ver_no TYPE zwarranty_header-version.

      LOOP AT create-z_r_otc_war_cert_vers ASSIGNING FIELD-SYMBOL(<lf_create_wcert>).

        IF <lf_create_wcert> IS ASSIGNED.

          lt_delvnum_list = CORRESPONDING #( create-z_i_otc_war_cert_item_vers MAPPING delno = delno_2 ).

          lt_delv_range = VALUE #( FOR ls_single IN create-z_i_otc_war_cert_item_vers ( low = |{ ls_single-delno_2 WIDTH = 10 ALIGN = RIGHT PAD = '0' }| option = 'EQ' sign = 'I' ) ).

          DELETE ADJACENT DUPLICATES FROM lt_delvnum_list.

          """"""""""""""""""""""""""""""""""""""""""""""""""""
          SELECT wcertno,version,createddate, COUNT( delno ) AS delvcount
          FROM z_r_otc_war_cert_head
          WHERE delno IN @lt_delv_range
          GROUP BY wcertno,createddate,version
          ORDER BY wcertno,createddate DESCENDING
          INTO TABLE @DATA(lt_found).
          """"""""""""""""""""""""""""""""""""""""""""""""""""

          IF sy-subrc = 0.
            DATA(ls_alldeliverieshavesamecert) = abap_false.
            LOOP AT lt_found INTO DATA(ls_group).
              IF ls_group-delvcount EQ lines( lt_delvnum_list ).
                ls_alldeliverieshavesamecert = abap_true.
                lv_exist_ver_no = ls_group-version.
                lv_exist_cert_no = ls_group-wcertno.
              ENDIF.
            ENDLOOP.


            IF ls_alldeliverieshavesamecert = abap_false AND lt_found IS NOT INITIAL.
              reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-003 }| )  ) ).
              "failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
              RETURN.
            ENDIF.

            IF <lf_create_wcert>-getversion EQ 'GET'.
              IF ls_alldeliverieshavesamecert = abap_true .
                reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information  text = lt_found[ 1 ]-version ) ) ).
                RETURN.
              ENDIF.
            ENDIF.
            "RETURN.

          ENDIF.

          IF <lf_create_wcert>-getversion EQ 'GET'.
            IF ls_alldeliverieshavesamecert = abap_false .
              reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information  text = TEXT-004 ) ) ).
              RETURN.
            ENDIF.
          ENDIF.

          "SELECT PrecedingDocument , SubsequentDocument FROM I_SDDocumentMultiLevelProcFlow WHERE PrecedingDocument IN @lt_delv_range AND SubsequentDocument <> ''  INTO TABLE @DATA(lt_followup_docs).
          SELECT DISTINCT deliverydocument FROM z_i_otc_del_followup_doc WHERE deliverydocument IN @lt_delv_range AND invoicedocument <> '' INTO TABLE @DATA(lt_followup_docs).


          IF sy-subrc <> 0.
            reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-000 }| )  ) ).
            RETURN.
            "failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
          ELSEIF lines( lt_delv_range ) <> lines( lt_delv_range ).
            reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-000 }| )  ) ).
            RETURN.

          ELSE.

            "SELECT InvoiceDocument FROM @lt_followup_docs AS FollowupDocs WHERE DeliveryDocument NOT IN @lt_delv_range INTO TABLE @lt_followup_docs.

*            IF sy-subrc = 0.
*              reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |Invoice is not created selected deliveries| )  ) ).
*             return.
*              "failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).
*            ENDIF.
          ENDIF.

        ELSE.
          reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-005 }| )  ) ).
          "failed-z_r_otc_war_cert_vers = VALUE #( ( %cid = <lf_key>-%cid ) ).

        ENDIF.
      ENDLOOP.

      DATA lv_new_cert_no TYPE zwarranty_header-wcert_no.
      DATA lv_new_ver_no TYPE zwarranty_header-version.
*      FINAL(lv_time) = cl_abap_context_info=>get_system_time(  ).
*      FINAL(lv_date) = cl_abap_context_info=>get_system_date( ).
*      DATA(lv_int) = 0.
*
*      SELECT MAX( wcertno ) FROM z_r_otc_war_cert_head INTO @DATA(ls_max_wcertno).
*      IF sy-subrc EQ 0.
*        IF ls_max_wcertno IS NOT INITIAL.
*
*          lv_int = ls_max_wcertno+5.
*          lv_int = lv_int + 1.
*          lv_new_cert_no = |{ ls_max_wcertno+0(4) }-{ lv_int WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
*          lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
*        ELSE.
*          lv_new_cert_no = |{ lv_date+0(4) }-{ 1 WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
*          lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
*
*        ENDIF.
*
*      ENDIF..
*
*
*
*      IF lv_exist_ver_no IS NOT INITIAL AND lv_exist_cert_no IS NOT INITIAL.
*        lv_int = lv_exist_cert_no+5.
*        lv_int = lv_int + 1.
*        lv_new_cert_no = lv_exist_cert_no.
*        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
*
*      ENDIF.

      lv_new_cert_no = create-z_r_otc_war_cert_vers[ 1 ]-wcertno.
      lv_new_ver_no = create-z_r_otc_war_cert_vers[ 1 ]-version.

      CLEAR : ls_dbitem_line, ls_updateitem.

*      READ ENTITIES OF z_r_otc_war_cert_vers
*      IN LOCAL MODE
*      ENTITY z_r_otc_war_cert_vers
*      BY \_item
*      ALL FIELDS WITH
*      VALUE #( (  %key = create-z_r_otc_war_cert_vers[ 1 ]-%key ) )
*      RESULT FINAL(lt_result).


      SELECT DISTINCT delno
      FROM z_r_otc_war_cert_head
      WHERE wcertno EQ @lv_exist_cert_no "and Version eq @lv_exist_ver_no
      INTO TABLE @DATA(lt_head_result).

      SELECT *
      FROM z_r_otc_war_cert_item
      WHERE wcertno EQ @lv_exist_cert_no AND version EQ @lv_exist_ver_no
      INTO TABLE @DATA(lt_result).

      IF lt_head_result IS INITIAL.
        "ls_dbheader_line = VALUE #( wcert_no = lv_new_cert_no version = lv_new_ver_no ).

        """"""""""""""""""""""""""""""""""""""""""""""
        SELECT *
        FROM i_deliverydocumentitem WITH PRIVILEGED ACCESS
        WHERE deliverydocument IN @lt_delv_range
        ORDER BY deliverydocument,deliverydocument
        DESCENDING INTO TABLE
        @DATA(lt_del_items).
        """"""""""""""""""""""""""""""""""""""""""""""

        DATA(lv_item_count) = 0.

        lt_updateitem = VALUE #(
        FOR ls_del_item IN lt_del_items
        INDEX INTO lv_rowid (
         wcertno = <lf_create_wcert>-wcertno
         version = <lf_create_wcert>-version
         delno = ls_del_item-deliverydocument
         item = lv_rowid
         delitemno = ls_del_item-deliverydocumentitem
         createddate = cl_abap_context_info=>get_system_date(  )
         )  ).

        lt_updateheader = VALUE #( FOR ls_del_num IN lt_delvnum_list ( wcertno = <lf_create_wcert>-wcertno  version = <lf_create_wcert>-version delno = ls_del_num-delno createddate = cl_abap_context_info=>get_system_date(  )  ) ).
        lt_header = CORRESPONDING #( lt_updateheader MAPPING FROM ENTITY ).


        lt_item = CORRESPONDING #(  lt_updateitem MAPPING FROM ENTITY ).


      ELSE.

        lt_updateitem = VALUE #(
        FOR ls_del_item_exist IN lt_result
        INDEX INTO lv_rowid (
         wcertno = <lf_create_wcert>-wcertno
         version = <lf_create_wcert>-version
         delno = ls_del_item_exist-delno
         item = ls_del_item_exist-item
         delitemno = ls_del_item_exist-delitemno
         createddate = cl_abap_context_info=>get_system_date(  )
         )  ).

        lt_updateheader = VALUE #( FOR ls_del_no IN lt_head_result ( wcertno = <lf_create_wcert>-wcertno  version = <lf_create_wcert>-version delno = ls_del_no-delno createddate = cl_abap_context_info=>get_system_date(  )  ) ).
        lt_header = CORRESPONDING #( lt_updateheader MAPPING FROM ENTITY ).


        lt_item = CORRESPONDING #(  lt_updateitem MAPPING FROM ENTITY ).


      ENDIF.


      """"""""""""""""""""""""""""""""""""""""""""""
      INSERT  zwarranty_header FROM TABLE @lt_header.
      """"""""""""""""""""""""""""""""""""""""""""""

      IF sy-subrc = 0 .
        """"""""""""""""""""""""""""""""""""""""""""""
        INSERT zwarranty_item FROM TABLE @lt_item.
        """"""""""""""""""""""""""""""""""""""""""""""
        IF sy-subrc <> 0 .
          reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error  text = |{ TEXT-001 }| )  ) ).
          RETURN.
        ENDIF.
      ENDIF.

      reported-z_r_otc_war_cert_vers = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success  text = |{ TEXT-006 }| ) ) ).

    ENDIF.

    IF update-z_r_otc_war_cert_vers IS NOT INITIAL.
      LOOP AT update-z_r_otc_war_cert_vers INTO DATA(ls_update).

        READ ENTITIES OF z_r_otc_war_cert_vers IN LOCAL MODE
        ENTITY z_r_otc_war_cert_vers
        BY \_item
        ALL FIELDS
        WITH
        VALUE #( ( %key = ls_update-%key ) )
        RESULT FINAL(lt_results).

        LOOP AT lt_results INTO DATA(ls_warr_item).
          CLEAR : ls_dbitem_line, ls_updateitem.

          READ ENTITIES OF z_r_otc_war_cert_head
          ENTITY warrantyheader
          ALL FIELDS
          WITH
          VALUE #( ( %key = CORRESPONDING #( ls_warr_item-%key ) ) )
          RESULT FINAL(lt_results_head).

          LOOP AT lt_results_head INTO DATA(ls_result_head).
            CLEAR : ls_dbheader_line, ls_updateheader.
            ls_updateheader = CORRESPONDING #( ls_result_head ).
            ls_updateheader = CORRESPONDING #( BASE ( ls_updateheader ) ls_update USING CONTROL  ).

            "ls_updateheader-%control-RequiredText = if_abap_behv=>mk-on.
            ls_dbheader_line = CORRESPONDING #( ls_updateheader MAPPING FROM ENTITY ).
            ls_dbheader_line-client =  sy-mandt.
            "UPDATE  zwarranty_header FROM @ls_dbheader_line.
          ENDLOOP.

*          ls_updateheader = CORRESPONDING #( ls_update ).
*          ls_updateheader = CORRESPONDING #( BASE ( ls_updateheader ) ls_warr_item  ).
*
*          "ls_updateheader-%control-RequiredText = if_abap_behv=>mk-on.
*          ls_dbheader_line = CORRESPONDING #( ls_updateheader MAPPING FROM ENTITY ).
*          "ls_dbheader_line = CORRESPONDING #( BASE ( ls_dbheader_line ) ls_updateheader-%key MAPPING FROM ENTITY ).
*
*          "ls_dbheader_line-add_text = 'xxxxxxxxxxxxxxxxxx'.
*          ls_dbheader_line-client =  sy-mandt.

          ls_updateitem = CORRESPONDING #( ls_warr_item ).
          ls_updateitem = CORRESPONDING #( BASE ( ls_updateitem ) ls_update USING CONTROL ).
          "ls_updateitem-DelNo = ls_warr_item-DelNo.
          "ls_updateitem-Item = ls_warr_item-Item.

          ls_dbitem_line = CORRESPONDING #(  ls_updateitem MAPPING FROM ENTITY ).
          "ls_dbitem_line-warranty_type = ls_update-IWarrantyType.
          "ls_dbitem_line-client =  sy-mandt.

          UPDATE  zwarranty_header FROM @ls_dbheader_line.
          IF sy-subrc = 0 .
            UPDATE zwarranty_item FROM @ls_dbitem_line.
            IF sy-subrc = 0 .
            ENDIF.
          ENDIF.
        ENDLOOP.
*                ls_updateheader = CORRESPONDING #( ls_update ).

*        "ls_updateheader-%control-RequiredText = if_abap_behv=>mk-on.
*        ls_dbheader_line = CORRESPONDING #( ls_updateheader MAPPING FROM ENTITY USING CONTROL ).
*        "ls_dbheader_line-add_text = 'xxxxxxxxxxxxxxxxxx'.
*        ls_dbheader_line-client =  sy-mandt.
*
*        ls_updateitem = CORRESPONDING #( ls_update ).
*        ls_dbitem_line = CORRESPONDING #( ls_updateitem MAPPING FROM ENTITY USING CONTROL ).
*        "ls_dbitem_line-warranty_type = ls_update-IWarrantyType.
*        "ls_dbitem_line-client =  sy-mandt.
*
*        UPDATE  zwarranty_header FROM @ls_dbheader_line.
*        if sy-subrc = 0 .
*         UPDATE zwarranty_item FROM @ls_dbitem_line.
*         IF sy-subrc = 0 .
*         ENDIF.
*        ENDIF.
      ENDLOOP.

    ENDIF.

    IF delete-z_r_otc_war_cert_vers IS NOT INITIAL.
      "DELETE FROM zwarranty_header WHERE 1 = 1.
      "DELETE FROM zwarranty_item WHERE 1 = 1.
*      LOOP AT update-z_r_otc_war_cert_vers INTO DATA(ls_delete).
*
*        ls_updateheader = CORRESPONDING #( ls_delete ).
*        ls_dbheader_line = CORRESPONDING #( ls_updateheader MAPPING FROM ENTITY ).
*        ls_dbheader_line-client =  sy-mandt.
*
*        ls_updateitem = CORRESPONDING #( ls_delete ).
*        ls_dbitem_line = CORRESPONDING #( ls_updateitem MAPPING FROM ENTITY ).
*        ls_dbitem_line-client =  sy-mandt.
*
*        "delete zwarranty_header FROM @ls_dbheader_line.
*        IF sy-subrc = 0 .
*          "MODIFY zwarranty_item FROM @ls_dbitem_line.
*          IF sy-subrc = 0 .
*          ENDIF.
*        ENDIF.
*      ENDLOOP.

    ENDIF.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

  METHOD adjust_numbers.

    TYPES: BEGIN OF zotcvbeln_s,
             delno TYPE vbeln,
           END OF zotcvbeln_s.
    DATA ls_max_wcertno TYPE zwarranty_header-wcert_no.
    DATA lv_new_cert_no TYPE zwarranty_header-wcert_no.
    DATA lv_new_ver_no TYPE zwarranty_header-version.
    FINAL(lv_time) = cl_abap_context_info=>get_system_time(  ).
    FINAL(lv_date) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_int) = 0.

    DATA lt_delvnum_list TYPE TABLE OF zotcvbeln_s.
    DATA lt_delv_range TYPE RANGE OF vbeln.
    DATA lv_exist_cert_no TYPE zwarranty_header-wcert_no.
    DATA lv_exist_ver_no TYPE zwarranty_header-version.

    IF mapped-z_r_otc_war_cert_vers IS NOT INITIAL.
      READ ENTITIES OF z_r_otc_war_cert_vers
      IN LOCAL MODE
      ENTITY z_r_otc_war_cert_vers
      BY \_item
      ALL FIELDS WITH
      VALUE #( (  %pid = mapped-z_r_otc_war_cert_vers[ 1 ]-%pid ) )
      RESULT FINAL(lt_result).

      lt_delvnum_list = CORRESPONDING #( lt_result MAPPING delno = delno_2 ).

      lt_delv_range = VALUE #( FOR ls_single IN lt_result ( low = |{ ls_single-delno_2 WIDTH = 10 ALIGN = RIGHT PAD = '0' }| option = 'EQ' sign = 'I' ) ).

      DELETE ADJACENT DUPLICATES FROM lt_delvnum_list.

      """"""""""""""""""""""""""""""""""""""""""""""""""""
      SELECT wcertno,version, COUNT( delno ) AS delvcount
      FROM z_r_otc_war_cert_head
      WHERE delno IN @lt_delv_range
      GROUP BY wcertno,version
      ORDER BY wcertno,version DESCENDING
      INTO TABLE @DATA(lt_found).

      IF sy-subrc EQ 0 .
        ls_max_wcertno = lt_found[ 1 ]-wcertno.
      ELSE.
        SELECT MAX( wcertno ) FROM z_r_otc_war_cert_head INTO @ls_max_wcertno.
      ENDIF.

      IF lt_found IS INITIAL.

        lv_int = ls_max_wcertno+5.
        lv_int = lv_int + 1.
        lv_new_cert_no = |{ lv_date+0(4) }-{ lv_int WIDTH = 11 ALIGN = RIGHT PAD = '0' }|.
        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.
      ELSE.
        lv_new_cert_no = ls_max_wcertno.
        lv_new_ver_no = |{ lv_date+6(2) }{ lv_date+4(2) }{ lv_date+2(2) }{ lv_time }|.

      ENDIF.

      DATA(ls_mapped_war_cer) = VALUE #( mapped-z_r_otc_war_cert_vers[ 1 ] OPTIONAL ).

      ls_mapped_war_cer-wcertno = lv_new_cert_no.
      ls_mapped_war_cer-version = lv_new_ver_no.
      APPEND CORRESPONDING #( ls_mapped_war_cer ) TO mapped-z_r_otc_war_cert_vers.

      LOOP AT lt_result INTO DATA(ls_war_cert_ver).

        ls_war_cert_ver-wcertno = lv_new_cert_no.
        ls_war_cert_ver-version = lv_new_ver_no.
        ls_war_cert_ver-delno = ls_war_cert_ver-delno_2.

        LOOP AT mapped-z_i_otc_war_cert_item_vers ASSIGNING FIELD-SYMBOL(<lf_war_cert_item>) USING KEY entity WHERE %key = ls_war_cert_ver-%key.
          <lf_war_cert_item> = CORRESPONDING #( ls_war_cert_ver ).
          "APPEND CORRESPONDING #( ls_war_cert_ver )  TO mapped-z_i_otc_war_cert_item_vers.

        ENDLOOP.


      ENDLOOP.

    ENDIF.



  ENDMETHOD.

ENDCLASS.
