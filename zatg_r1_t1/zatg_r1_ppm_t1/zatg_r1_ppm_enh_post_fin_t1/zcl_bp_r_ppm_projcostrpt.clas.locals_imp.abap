CLASS lhc_costrptheader DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR costrptheader RESULT result.

    METHODS detreportstatus FOR DETERMINE ON SAVE
      IMPORTING keys FOR costrptheader~detreportstatus.
    METHODS validatestatus FOR VALIDATE ON SAVE
      IMPORTING keys FOR costrptheader~validatestatus.
    METHODS authorizationcheck FOR MODIFY
      IMPORTING keys FOR ACTION costrptheader~authorizationcheck RESULT result.

ENDCLASS.

CLASS lhc_costrptheader IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD detreportstatus.

    READ ENTITIES OF z_r_ppm_projectcostrptheader IN LOCAL MODE
   ENTITY costrptheader
   ALL FIELDS WITH CORRESPONDING #( keys )
   RESULT FINAL(lt_result).

    DATA(ls_result) = VALUE #( lt_result[ 1 ] OPTIONAL  ).


    SELECT *
    FROM z_i_ppm_projcostheaderdata
    WHERE projectinternalid = @ls_result-projectnumber
    INTO TABLE @DATA(lt_headerdata).                      "#EC CI_SUBRC

    IF lines( keys ) > 0 AND lines( lt_headerdata ) > 0.
      MODIFY ENTITIES OF z_r_ppm_projectcostrptheader IN LOCAL MODE
      ENTITY costrptheader
      UPDATE
      FROM VALUE #( ( %key = keys[ 1 ]-%key reportstatus = '1'
                      %control-reportnumber = if_abap_behv=>mk-on
                      %control-projectqs = if_abap_behv=>mk-on
                      %control-projectmanager = if_abap_behv=>mk-on
                      %control-clientname = if_abap_behv=>mk-on
                      projectstatus = lt_headerdata[ 1 ]-projectstatus
                      projectqs = lt_headerdata[ 1 ]-projectqs
                      projectmanager = lt_headerdata[ 1 ]-projectmanager
                      clientname = lt_headerdata[ 1 ]-clientname ) ).
    ENDIF.

  ENDMETHOD.

  METHOD validatestatus.
    READ ENTITIES OF z_r_ppm_projectcostrptheader IN LOCAL MODE
      ENTITY costrptheader
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT FINAL(lt_result).

    LOOP AT lt_result INTO FINAL(ls_pay_cert).

      SELECT SINGLE
      FROM z_r_ppm_projectcostrptheader
      FIELDS reportstatus
      WHERE reportnumber = @ls_pay_cert-reportnumber
      INTO @DATA(lv_status).                              "#EC CI_SUBRC

      IF sy-subrc EQ 0.
        CASE lv_status.
          WHEN 1.
            CASE ls_pay_cert-reportstatus .
              WHEN 3 OR 4 OR 5.
                failed-costrptheader = VALUE #( ( %pky = ls_pay_cert-%key  )  ).
                reported-costrptheader = VALUE #( ( %pky = ls_pay_cert-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-000 }| )  ) ).
            ENDCASE.

          WHEN 2.
            CASE ls_pay_cert-reportstatus .
              WHEN 4 OR 5.
                failed-costrptheader = VALUE #( ( %pky = ls_pay_cert-%key  )  ).
                reported-costrptheader = VALUE #( ( %pky = ls_pay_cert-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-000 }| )  ) ).
            ENDCASE.

          WHEN 4.
            CASE ls_pay_cert-reportstatus .
              WHEN 1 OR 2 OR 5.
                failed-costrptheader = VALUE #( ( %pky = ls_pay_cert-%key  )  ).
                reported-costrptheader = VALUE #( ( %pky = ls_pay_cert-%key %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |{ TEXT-000 }| )  ) ).
            ENDCASE.

        ENDCASE.

      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD authorizationcheck.
    DATA: lv_subrc TYPE sy-subrc.
    DATA: lv_activity   TYPE activ_auth,
          lv_authorized TYPE abap_boolean,
          lv_message    TYPE symsgno.

    " Initialize
    CLEAR: lv_authorized, lv_message.

    IF lines( keys ) > 0.
      lv_activity = keys[ 1 ]-%param-activity.


      " Perform authorization check - only activity required
      AUTHORITY-CHECK OBJECT 'ZPPM_PRCOR'
        ID 'ACTVT' FIELD lv_activity.

      lv_subrc = sy-subrc.

      "    lv_authorized = 'X'.

      IF lv_subrc = 0.
        lv_authorized = 'X'.
        lv_message = 1.
      ELSE.
        lv_authorized = ''.
        CASE lv_subrc.
          WHEN 4.
            lv_message = 2.
          WHEN 8.
            lv_message = 3.
          WHEN 12.
            lv_message = 4.
          WHEN 16.
            lv_message = 5.
          WHEN OTHERS.
            lv_message = 6.
        ENDCASE.

        reported-costdetail = VALUE #( ( %cid = keys[ 1 ]-%cid
                                         %msg = new_message( severity = if_abap_behv_message=>severity-error
                                                             id = 'ZATG_PPM'
                                                             number = lv_message
                                                             ) ) ).
      ENDIF.

      result = VALUE #( ( %cid = keys[ 1 ]-%cid %param-authorized = lv_authorized ) ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_z_r_ppm_projectcostrpthead DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lhc_z_r_ppm_projectcostrpthead IMPLEMENTATION.

  METHOD save_modified.
    DATA lt_header   TYPE TABLE OF zppm_hcvr.
    DATA ls_dbheader_line LIKE LINE OF  lt_header.
    DATA lt_updateheader TYPE TABLE FOR UPDATE z_r_ppm_projectcostrptheader  .
    DATA ls_updateheader LIKE LINE OF lt_updateheader .

*    data lt_costdetail TYPE TABLE OF zppm_ccvr.
*    data lt_dbcostdet_line TYPE TABLE OF zppm_ccvr.
*    DATA lt_updatecostdet TYPE TABLE FOR UPDATE Z_I_PPM_ProjectCostDetail  .
*    DATA ls_updatecostdet LIKE LINE OF lt_updatecostdet .

    LOOP AT create-costrptheader INTO DATA(ls_create_req).
      "CLEAR : ls_dbitem_line, ls_updateitem.

      READ ENTITIES OF z_r_ppm_projectcostrptheader IN LOCAL MODE
      ENTITY costrptheader
      ALL FIELDS
      WITH
      VALUE #( ( %key = CORRESPONDING #( ls_create_req-%key ) ) )
      RESULT FINAL(lt_results_head).

      ls_dbheader_line = CORRESPONDING #( ls_create_req MAPPING FROM ENTITY USING CONTROL ).


      "DATA(ls_report_cre) = VALUE #( lt_results_head[ reportnumber = ls_create_req-reportnumber ] OPTIONAL ).
      SELECT SINGLE *
      FROM @lt_results_head AS head
      WHERE reportnumber = @ls_create_req-reportnumber
      INTO @DATA(ls_report_cre).                          "#EC CI_SUBRC

      ls_dbheader_line-client =  sy-mandt.
      ls_dbheader_line-zhcvrnum = ls_report_cre-reportnumber.
      ls_dbheader_line-psphi = ls_report_cre-projectnumber.
      ls_dbheader_line-zhcvrmon = ls_report_cre-reportingmonth.

      """"""""""""""""""""""""""""""""""""""""""""""
      INSERT  zppm_hcvr FROM @ls_dbheader_line.           "#EC CI_SUBRC
      """"""""""""""""""""""""""""""""""""""""""""""

      IF sy-subrc <> 0 .
        reported-costrptheader = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success  text = |{ TEXT-001 }| ) ) ).
      ENDIF.


      IF lines( create-costrptheader ) > 0.

        IF create-costrptheader[ 1 ]-itemreport = abap_false.
          LOOP AT create-costdetail INTO DATA(ls_costdet_cre) WHERE hierarchylevel = 2 OR hierarchylevel = 3 OR hierarchylevel = 4.

            DATA ls_dbcostdet TYPE zppm_ccvr.
            DATA lt_dbcostdet TYPE TABLE OF zppm_ccvr.

            "ls_updatecostdet = CORRESPONDING #( ls_costdetail ).
            ls_dbcostdet = CORRESPONDING #( ls_costdet_cre MAPPING FROM ENTITY USING CONTROL ).

            INSERT zppm_ccvr FROM @ls_dbcostdet.          "#EC CI_SUBRC

          ENDLOOP.
        ENDIF.

        IF create-costrptheader[ 1 ]-itemreport = abap_true.
          LOOP AT create-costdetail INTO ls_costdet_cre WHERE hierarchylevel = 2 OR hierarchylevel = 3 OR hierarchylevel = 4.
            CLEAR ls_dbcostdet.
            DATA(lv_children) = 0.

            ls_dbcostdet = CORRESPONDING #( ls_costdet_cre MAPPING FROM ENTITY USING CONTROL ).

            IF ls_costdet_cre-hierarchylevel = 2 .

              LOOP AT create-costdetail INTO DATA(ls_costitem_cre) WHERE hierarchylevel = 5 AND wbslevel2 = ls_costdet_cre-wbslevel2.

                DATA ls_dbcostitem TYPE zppm_ccvr.
                DATA lt_dbcostitem TYPE TABLE OF zppm_ccvr.

                lv_children = 1 + lv_children.

                ls_dbcostitem = ls_dbcostdet.

                ls_dbcostitem-sequence = ls_costitem_cre-counter.
                ls_dbcostitem-ebeln = ls_costitem_cre-ponumber.
                ls_dbcostitem-zccvritem = ls_costitem_cre-item.
                ls_dbcostitem-zccvritxt = ls_costitem_cre-itemtext.
                ls_dbcostitem-orgwtk = ls_costitem_cre-povalue.
                ls_dbcostitem-zccvruc = ls_costitem_cre-undercost.
                ls_dbcostitem-zccvroc = ls_costitem_cre-overcost.
                ls_dbcostitem-zccvrptl = ls_costitem_cre-previoustotalliability.
                ls_dbcostitem-zccvrmm = ls_costitem_cre-monthsmovement.
                ls_dbcostitem-zccvrpfc = ls_costitem_cre-projectedfinalcost.

                INSERT zppm_ccvr FROM @ls_dbcostitem.     "#EC CI_SUBRC

                CLEAR ls_dbcostitem.

              ENDLOOP.

              IF lv_children = 0.
                INSERT zppm_ccvr FROM @ls_dbcostdet.      "#EC CI_SUBRC
              ENDIF.

              CONTINUE.
            ENDIF.

            IF ls_costdet_cre-hierarchylevel = 3 .

              LOOP AT create-costdetail INTO ls_costitem_cre WHERE hierarchylevel = 5 AND wbslevel3 = ls_costdet_cre-wbslevel3.

*              DATA ls_dbcostitem TYPE zppm_ccvr.
*              DATA lt_dbcostitem TYPE TABLE OF zppm_ccvr.

                lv_children = 1 + lv_children.

                ls_dbcostitem = ls_dbcostdet.

                ls_dbcostitem-sequence = ls_costitem_cre-counter.
                ls_dbcostitem-ebeln = ls_costitem_cre-ponumber.
                ls_dbcostitem-zccvritem = ls_costitem_cre-item.
                ls_dbcostitem-zccvritxt = ls_costitem_cre-itemtext.
                ls_dbcostitem-orgwtk = ls_costitem_cre-povalue.
                ls_dbcostitem-zccvruc = ls_costitem_cre-undercost.
                ls_dbcostitem-zccvroc = ls_costitem_cre-overcost.
                ls_dbcostitem-zccvrptl = ls_costitem_cre-previoustotalliability.
                ls_dbcostitem-zccvrmm = ls_costitem_cre-monthsmovement.
                ls_dbcostitem-zccvrpfc = ls_costitem_cre-projectedfinalcost.

                INSERT zppm_ccvr FROM @ls_dbcostitem.     "#EC CI_SUBRC

                CLEAR ls_dbcostitem.

              ENDLOOP.

              IF lv_children = 0.
                INSERT zppm_ccvr FROM @ls_dbcostdet.      "#EC CI_SUBRC
              ENDIF.

              CONTINUE.

            ENDIF.



            IF ls_costdet_cre-hierarchylevel = 4 .

              LOOP AT create-costdetail INTO ls_costitem_cre WHERE hierarchylevel = 5 AND wbslevel4 = ls_costdet_cre-wbslevel4.

*              DATA ls_dbcostitem TYPE zppm_ccvr.
*              DATA lt_dbcostitem TYPE TABLE OF zppm_ccvr.

                lv_children = 1 + lv_children.

                ls_dbcostitem = ls_dbcostdet.

                ls_dbcostitem-sequence = ls_costitem_cre-counter.
                ls_dbcostitem-ebeln = ls_costitem_cre-ponumber.
                ls_dbcostitem-zccvritem = ls_costitem_cre-item.
                ls_dbcostitem-zccvritxt = ls_costitem_cre-itemtext.
                ls_dbcostitem-orgwtk = ls_costitem_cre-povalue.
                ls_dbcostitem-zccvruc = ls_costitem_cre-undercost.
                ls_dbcostitem-zccvroc = ls_costitem_cre-overcost.
                ls_dbcostitem-zccvrptl = ls_costitem_cre-previoustotalliability.
                ls_dbcostitem-zccvrmm = ls_costitem_cre-monthsmovement.
                ls_dbcostitem-zccvrpfc = ls_costitem_cre-projectedfinalcost.

                INSERT zppm_ccvr FROM @ls_dbcostitem.     "#EC CI_SUBRC

                CLEAR ls_dbcostitem.

              ENDLOOP.

              IF lv_children = 0.
                INSERT zppm_ccvr FROM @ls_dbcostdet.      "#EC CI_SUBRC
              ENDIF.

              CONTINUE.

            ENDIF.
          ENDLOOP.

        ENDIF.

      ENDIF.

    ENDLOOP.

    LOOP AT update-costrptheader INTO DATA(ls_update_req).
      CLEAR : ls_dbheader_line.

      READ ENTITIES OF z_r_ppm_projectcostrptheader IN LOCAL MODE
      ENTITY costrptheader
      ALL FIELDS
      WITH
      VALUE #( ( %key = CORRESPONDING #( ls_update_req-%key ) ) )
      RESULT FINAL(lt_results_head_2).
      "DATA(ls_report) = VALUE #( lt_results_head_2[ reportnumber = ls_update_req-reportnumber ] OPTIONAL ).

      SELECT SINGLE *
      FROM @lt_results_head_2 AS head
      WHERE reportnumber = @ls_update_req-reportnumber
      INTO @DATA(ls_report).                              "#EC CI_SUBRC

      SELECT * FROM zppm_hcvr WHERE zhcvrnum = @ls_update_req-reportnumber INTO TABLE @DATA(lt_hcvr). "#EC CI_SUBRC

      DATA: ls_update LIKE ls_update_req.

      ls_update = CORRESPONDING #( ls_report  ).
      ls_dbheader_line = CORRESPONDING #( ls_update MAPPING FROM ENTITY ).
      ls_dbheader_line = CORRESPONDING #( BASE ( ls_dbheader_line ) ls_update_req MAPPING FROM ENTITY USING CONTROL ).


      """"""""""""""""""""""""""""""""""""""""""""""
      UPDATE  zppm_hcvr FROM @ls_dbheader_line.           "#EC CI_SUBRC
      """"""""""""""""""""""""""""""""""""""""""""""

      IF sy-subrc <> 0 .
        "reported-costrptheader = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success  text = |Error Occured| ) ) ).
      ENDIF.


    ENDLOOP.

    LOOP AT update-costdetail INTO DATA(ls_costdetail) WHERE hierarchylevel = 2 OR hierarchylevel = 3 OR hierarchylevel = 4.

      DATA ls_dbcostdetail TYPE zppm_ccvr.
      DATA lt_dbcostdet_line TYPE TABLE OF zppm_ccvr.
      DATA lt_updatecostdet TYPE TABLE FOR UPDATE z_i_ppm_projectcostdetail  .
      DATA ls_updatecostdet LIKE LINE OF lt_updatecostdet .


      SELECT SINGLE *
      FROM zppm_ccvr
      WHERE zhcvrnum = @ls_costdetail-reportnumber
              AND zccvrwbs1 = @ls_costdetail-wbslevel2
              AND zccvrwbs2 = @ls_costdetail-wbslevel3
              AND zccvrwbs3 = @ls_costdetail-wbslevel4
      INTO CORRESPONDING FIELDS OF @ls_dbcostdetail.      "#EC CI_SUBRC

      "ls_updatecostdet = CORRESPONDING #( ls_costdetail ).
      ls_dbcostdetail = CORRESPONDING #( BASE ( ls_dbcostdetail ) ls_costdetail MAPPING FROM ENTITY USING CONTROL ).

      UPDATE zppm_ccvr FROM @ls_dbcostdetail.             "#EC CI_SUBRC
    ENDLOOP.


    IF update-costitem IS NOT INITIAL.
      DATA ls_db_ccvr_w TYPE zppm_ccvr.
      DATA ls_db_ccvr_w4 TYPE zppm_ccvr.
      DATA ls_db_ccvr_w4i TYPE zppm_ccvr.
      DATA lt_db_ccvr_w TYPE TABLE OF zppm_ccvr.
      DATA ls_db_temp_w4 TYPE zppm_ccvr.
      DATA lt_db_ccvr_w4 TYPE TABLE OF zppm_ccvr.
      DATA lt_db_ccvr_w4i TYPE TABLE OF zppm_ccvr.
      DATA ls_up_r_costitem_w LIKE LINE OF update-costitem .
      DATA ls_up_r_costitem_w2 LIKE LINE OF update-costitem.
      DATA ls_up_r_costitem_w3 LIKE LINE OF update-costitem.
      DATA ls_up_r_costitem_w4 LIKE LINE OF update-costitem.
      DATA ls_up_r_costitem_w4i LIKE LINE OF update-costitem.

      LOOP AT update-costitem INTO ls_up_r_costitem_w WHERE hierarchylevel = 2 OR hierarchylevel = 3 OR hierarchylevel = 4 OR hierarchylevel = 5.
        IF ls_up_r_costitem_w-hierarchylevel = 5.

          ls_up_r_costitem_w2 = VALUE #( update-costitem[ wbslevel2 = ls_up_r_costitem_w-wbslevel2 wbslevel3 = ls_up_r_costitem_w-wbslevel3 wbslevel4 = ls_up_r_costitem_w-wbslevel4 hierarchylevel = 2  ] OPTIONAL ).
          ls_up_r_costitem_w3 = VALUE #( update-costitem[ wbslevel2 = ls_up_r_costitem_w-wbslevel2 wbslevel3 = ls_up_r_costitem_w-wbslevel3 wbslevel4 = ls_up_r_costitem_w-wbslevel4 hierarchylevel = 3 ] OPTIONAL ).
          ls_up_r_costitem_w4 = VALUE #( update-costitem[ wbslevel2 = ls_up_r_costitem_w-wbslevel2 wbslevel3 = ls_up_r_costitem_w-wbslevel3 wbslevel4 = ls_up_r_costitem_w-wbslevel4 hierarchylevel = 4  ] OPTIONAL ).

          IF ls_up_r_costitem_w2 IS INITIAL AND ls_up_r_costitem_w3 IS INITIAL AND ls_up_r_costitem_w4 IS INITIAL.

            ls_up_r_costitem_w4i = ls_up_r_costitem_w.

            SELECT *
            FROM zppm_ccvr
            WHERE zhcvrnum = @ls_up_r_costitem_w4i-reportnumber
                    AND zccvrwbs1 = @ls_up_r_costitem_w4i-wbslevel2
                    AND zccvrwbs2 = @ls_up_r_costitem_w4i-wbslevel3
                    AND zccvrwbs3 = @ls_up_r_costitem_w4i-wbslevel4
                    AND ebeln = @ls_up_r_costitem_w4i-ponumber
            "AND zccvritem = @ls_up_r_costitem_w4i-item
            INTO TABLE @lt_db_ccvr_w4.                    "#EC CI_SUBRC

            ls_db_ccvr_w4i = lt_db_ccvr_w4[ 1 ].
            ls_db_ccvr_w4i = CORRESPONDING #( BASE ( ls_db_ccvr_w4i ) ls_up_r_costitem_w4 MAPPING FROM ENTITY USING CONTROL ).
            ls_db_ccvr_w4i = CORRESPONDING #( BASE ( ls_db_ccvr_w4i ) ls_up_r_costitem_w4i MAPPING FROM ENTITY USING CONTROL ).

            UPDATE zppm_ccvr FROM @ls_db_ccvr_w4i.        "#EC CI_SUBRC

            CLEAR ls_db_ccvr_w4i.
            CLEAR lt_db_ccvr_w4.

            IF sy-subrc <> 0 .
            ENDIF.

            CONTINUE.


          ENDIF.

        ENDIF.

        DATA(lv_w4i_exist) = abap_false.

        IF ls_up_r_costitem_w-hierarchylevel = 5.

          "ls_up_r_costitem_w4 = VALUE #( update-costitem[ wbslevel4 = ls_up_r_costitem_w4i-wbslevel4 hierarchylevel = 4  ] OPTIONAL ).
          ls_up_r_costitem_w2 = VALUE #( update-costitem[ wbslevel2 = ls_up_r_costitem_w-wbslevel2 wbslevel3 = ls_up_r_costitem_w-wbslevel3 wbslevel4 = ls_up_r_costitem_w-wbslevel4 hierarchylevel = 2  ] OPTIONAL ).
          ls_up_r_costitem_w3 = VALUE #( update-costitem[ wbslevel2 = ls_up_r_costitem_w-wbslevel2 wbslevel3 = ls_up_r_costitem_w-wbslevel3 wbslevel4 = ls_up_r_costitem_w-wbslevel4 hierarchylevel = 3 ] OPTIONAL ).
          ls_up_r_costitem_w4 = VALUE #( update-costitem[ wbslevel2 = ls_up_r_costitem_w-wbslevel2 wbslevel3 = ls_up_r_costitem_w-wbslevel3 wbslevel4 = ls_up_r_costitem_w-wbslevel4 hierarchylevel = 4  ] OPTIONAL ).

          IF ls_up_r_costitem_w2 IS INITIAL .
            ls_up_r_costitem_w4 = ls_up_r_costitem_w2.
          ENDIF.
          IF ls_up_r_costitem_w3 IS INITIAL.
            ls_up_r_costitem_w4 = ls_up_r_costitem_w3.
          ENDIF.
          IF ls_up_r_costitem_w4 IS INITIAL.
            ls_up_r_costitem_w4 = ls_up_r_costitem_w4.
          ENDIF.

          IF ls_up_r_costitem_w4 IS NOT INITIAL.


            SELECT *
            FROM zppm_ccvr
            WHERE zhcvrnum = @ls_up_r_costitem_w4i-reportnumber
                    AND zccvrwbs1 = @ls_up_r_costitem_w4i-wbslevel2
                    AND zccvrwbs2 = @ls_up_r_costitem_w4i-wbslevel3
                    AND zccvrwbs3 = @ls_up_r_costitem_w4i-wbslevel4
                    AND ebeln = @ls_up_r_costitem_w4i-ponumber
            "AND zccvritem = @ls_up_r_costitem_w4i-item
            INTO TABLE @lt_db_ccvr_w4i.                   "#EC CI_SUBRC

            ls_db_ccvr_w4i = lt_db_ccvr_w4i[ 1 ].
            ls_db_ccvr_w4i = CORRESPONDING #( BASE ( ls_db_ccvr_w4i ) ls_up_r_costitem_w4 MAPPING FROM ENTITY USING CONTROL ).
            ls_db_ccvr_w4i = CORRESPONDING #( BASE ( ls_db_ccvr_w4i ) ls_up_r_costitem_w4i MAPPING FROM ENTITY USING CONTROL ).

            UPDATE zppm_ccvr FROM @ls_db_ccvr_w4i.        "#EC CI_SUBRC

            CLEAR ls_db_ccvr_w4i.
            "CLEAR lt_db_ccvr_w4.

            IF sy-subrc <> 0 .
            ENDIF.

          ENDIF.

          CLEAR lt_db_ccvr_w4.
        ENDIF.

        " hierarchylevel = 2 or 3 0r 4 with no item level
        IF ls_up_r_costitem_w-hierarchylevel <> 5.
          LOOP AT update-costitem  INTO ls_up_r_costitem_w4i WHERE
                                                                    hierarchylevel = 5
                                                                    AND wbslevel2 = ls_up_r_costitem_w-wbslevel2
                                                                    AND  wbslevel3 = ls_up_r_costitem_w-wbslevel3
                                                                    AND  wbslevel4 = ls_up_r_costitem_w-wbslevel4.
            lv_w4i_exist = abap_true.
            EXIT.
          ENDLOOP.

          IF lv_w4i_exist = abap_false.
            SELECT *
            FROM zppm_ccvr
            WHERE zhcvrnum = @ls_up_r_costitem_w-reportnumber
                   AND zccvrwbs1 = @ls_up_r_costitem_w-wbslevel2
                    AND zccvrwbs2 = @ls_up_r_costitem_w-wbslevel3
                    AND zccvrwbs3 = @ls_up_r_costitem_w-wbslevel4
            INTO TABLE @lt_db_ccvr_w4.                    "#EC CI_SUBRC

            LOOP AT lt_db_ccvr_w4 INTO ls_db_ccvr_w.
              ls_db_ccvr_w = CORRESPONDING #( BASE ( ls_db_ccvr_w ) ls_up_r_costitem_w MAPPING FROM ENTITY USING CONTROL ).

              UPDATE zppm_ccvr FROM @ls_db_ccvr_w.        "#EC CI_SUBRC

              CLEAR ls_db_ccvr_w.

              IF sy-subrc <> 0 .
              ENDIF.
            ENDLOOP.
          ENDIF.

        ENDIF.

      ENDLOOP.



    ENDIF.



  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
