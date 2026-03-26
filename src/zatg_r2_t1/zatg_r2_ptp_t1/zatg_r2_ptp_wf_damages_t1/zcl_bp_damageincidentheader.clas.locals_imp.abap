CLASS lhc_vendoremail DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR vendoremail RESULT result.

ENDCLASS.

CLASS lhc_vendoremail IMPLEMENTATION.

  METHOD get_instance_features.
    DATA: lv_edit_flag   TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-disabled,
          lv_delete_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-disabled.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY vendoremail
    FIELDS ( incidentstatus respperson createdby ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_read_email).

    IF lt_read_email IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT lt_read_email INTO DATA(lv_read_email).

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Edit Button
      IF lv_read_email-createdby = sy-uname
      OR ( lv_read_email-incidentstatus = zif_ptp_damageincident=>gc_incident_status_2 AND lv_read_email-respperson = sy-uname ).
        lv_edit_flag = if_abap_behv=>fc-o-enabled.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Delete Button
      IF lv_read_email-createdby = sy-uname.
        lv_delete_flag = if_abap_behv=>fc-o-enabled.
      ENDIF.

      APPEND VALUE #(
                  %tky = lv_read_email-%tky
                  %update = lv_edit_flag
                  %delete = lv_delete_flag
                   ) TO result .

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_incitem DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR incitem RESULT result.

    METHODS item_delete FOR MODIFY
      IMPORTING keys FOR ACTION incitem~item_delete.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR incitem RESULT result.

ENDCLASS.

CLASS lhc_incitem IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD item_delete.
    DATA: lt_fail_item   TYPE RESPONSE FOR FAILED z_r_ptp_damageincidentheader,
          lt_repo_item   TYPE RESPONSE FOR REPORTED z_r_ptp_damageincidentheader,
          lt_result_item TYPE TABLE FOR READ RESULT z_i_ptp_damageincidentitem,
          lt_valid_item  TYPE STANDARD TABLE OF z_i_ptp_damageincidentitem.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incitem
    FIELDS ( isdeleted )  WITH CORRESPONDING #( keys )
    RESULT lt_result_item
    FAILED lt_fail_item.

    LOOP AT lt_result_item INTO DATA(lv_item).
      IF lv_item-isdeleted = abap_false.
        APPEND lv_item-%data TO lt_valid_item.
      ENDIF.
    ENDLOOP.

    IF lt_valid_item IS NOT INITIAL.
      MODIFY ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
      ENTITY incitem
      UPDATE FIELDS ( isdeleted )
      WITH VALUE #( FOR lv_key IN keys ( %tky = lv_key-%tky
                                      isdeleted = abap_true ) )
      FAILED lt_fail_item
      REPORTED lt_repo_item.

      APPEND VALUE #( %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text     = TEXT-000
                             ) ) TO reported-incitem.
    ELSE.
      APPEND VALUE #( %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = TEXT-001
                             ) ) TO reported-incitem.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.
    DATA: lv_edit_flag   TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-disabled,
          lv_delete_flag TYPE abp_behv_flag VALUE if_abap_behv=>fc-o-enabled.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incitem
    FIELDS ( incidentstatus createdby isdeleted ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_read_item).

    IF lt_read_item IS INITIAL.
      RETURN.
    ENDIF.

    LOOP  AT lt_read_item INTO DATA(lv_read_item).

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Edit Button
      IF lv_read_item-createdby = sy-uname AND lv_read_item-isdeleted IS INITIAL.
        lv_edit_flag = if_abap_behv=>fc-o-enabled.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Delete Button
      IF lv_read_item-incidentstatus <> zif_ptp_damageincident=>gc_incident_status_1.
        lv_delete_flag = if_abap_behv=>fc-o-disabled.
      ENDIF.

      APPEND VALUE #(
                  %tky = lv_read_item-%tky
                  %update = lv_edit_flag
                  %delete = lv_delete_flag
                  %features-%action-item_delete = lv_edit_flag
                   ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_incheader DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR incheader RESULT result.
    METHODS incidentsource FOR DETERMINE ON SAVE
      IMPORTING keys FOR incheader~incidentsource.
    METHODS incidentstatus FOR DETERMINE ON SAVE
      IMPORTING keys FOR incheader~incidentstatus.
    METHODS mandatory_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR incheader~mandatory_check.
    METHODS mark_as_complete FOR MODIFY
      IMPORTING keys FOR ACTION incheader~mark_as_complete.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR incheader RESULT result.
    METHODS precheck_update FOR PRECHECK
      IMPORTING entities FOR UPDATE incheader.
    METHODS precheck_delete FOR PRECHECK
      IMPORTING keys FOR DELETE incheader.
    METHODS submit_to_next FOR MODIFY
      IMPORTING keys FOR ACTION incheader~submit_to_next.
    METHODS advance_search FOR READ
      IMPORTING keys FOR FUNCTION incheader~advance_search RESULT result.
    METHODS report_preview FOR READ
      IMPORTING keys FOR FUNCTION incheader~report_preview RESULT result.
    METHODS resppersonstatus FOR DETERMINE ON SAVE
      IMPORTING keys FOR incheader~resppersonstatus.
ENDCLASS.

CLASS lhc_incheader IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD incidentsource.
    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentsource )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_incheaders).

    DELETE lt_incheaders WHERE incidentsource IS NOT INITIAL.

    IF  lt_incheaders IS NOT INITIAL.
      MODIFY ENTITIES OF  z_r_ptp_damageincidentheader IN LOCAL MODE
      ENTITY incheader
      UPDATE FIELDS ( incidentsource )
      WITH VALUE #( FOR lv_header IN lt_incheaders ( %tky = lv_header-%tky
                                                      incidentsource = 'MANUAL' ) )
      REPORTED DATA(lt_reported).
    ENDIF.
  ENDMETHOD.

  METHOD incidentstatus.
    DATA: lt_reported       TYPE RESPONSE FOR REPORTED z_r_ptp_damageincidentheader.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentstatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_incheaders).

    DELETE lt_incheaders WHERE incidentstatus IS NOT INITIAL.

    IF lt_incheaders IS NOT INITIAL.
      MODIFY ENTITIES OF  z_r_ptp_damageincidentheader IN LOCAL MODE
      ENTITY incheader
      UPDATE FIELDS ( incidentstatus )
      WITH VALUE #( FOR lv_open IN lt_incheaders ( %tky = lv_open-%tky
                                                      incidentstatus = zif_ptp_damageincident=>gc_incident_status_1 ) )
      REPORTED lt_reported.
    ENDIF.
  ENDMETHOD.

  METHOD mandatory_check.
    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( resolution respteam incidenttitle priority useraction incidenttype )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_incheaders).

    LOOP AT lt_incheaders INTO DATA(lv_incheader).
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Incident Type
      IF lv_incheader-incidenttype IS INITIAL.
        APPEND VALUE #( %tky = lv_incheader-%tky ) TO failed-incheader.

        APPEND VALUE #( %tky = lv_incheader-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-009 "'Incident Type is mandatory'
                         )
                        %element-incidenttype = if_abap_behv=>mk-on
                                ) TO reported-incheader.
      ENDIF.


      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Priority
      IF lv_incheader-priority IS INITIAL.
        APPEND VALUE #( %tky = lv_incheader-%tky ) TO failed-incheader.

        APPEND VALUE #( %tky = lv_incheader-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-010 "'Priority is mandatory'
                                 )
                        %element-priority = if_abap_behv=>mk-on
                                ) TO reported-incheader.
      ENDIF.


      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Resolution
      IF lv_incheader-resolution IS INITIAL.
        APPEND VALUE #( %tky = lv_incheader-%tky ) TO failed-incheader.

        APPEND VALUE #( %tky = lv_incheader-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-011 "'Resolution is mandatory'
                                 )
                        %element-resolution = if_abap_behv=>mk-on
                                ) TO reported-incheader.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Responsible Team
      IF lv_incheader-respteam IS INITIAL.
        APPEND VALUE #( %tky = lv_incheader-%tky ) TO failed-incheader.

        APPEND VALUE #( %tky = lv_incheader-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-012 "'Responsible Team is mandatory'
                                 )
                        %element-respteam = if_abap_behv=>mk-on
                                ) TO reported-incheader.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " Incident Title
      IF lv_incheader-incidenttitle IS INITIAL AND lv_incheader-useraction IS INITIAL .
        APPEND VALUE #( %tky = lv_incheader-%tky ) TO failed-incheader.

        APPEND VALUE #( %tky = lv_incheader-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-013 "'Title is mandatory'
                                 )
                        %element-incidenttitle = if_abap_behv=>mk-on
                                ) TO reported-incheader.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "validate for delegate user
      IF lv_incheader-respperson NE ''.
        DATA(lv_wf_type_upper) = to_upper( lv_incheader-incidenttype ).
        SELECT SINGLE *  FROM zptp_dmg_wf_dele  WHERE
                responsible_person = @lv_incheader-respperson AND wf_type = @lv_wf_type_upper AND wf_urole = @lv_incheader-respteam AND
                valid_from LE @sy-datum AND vlaid_to GE @sy-datum INTO @DATA(ls_delegate_user).

        IF sy-subrc EQ 0.
          DATA(lv_message) = |{ TEXT-014 } { ls_delegate_user-delegated_person }|.

          APPEND VALUE #( %tky = lv_incheader-%tky ) TO failed-incheader.

          APPEND VALUE #( %tky = lv_incheader-%tky
                  %msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-error
                           text     = lv_message )
                  %element-incidenttitle = if_abap_behv=>mk-on
                          ) TO reported-incheader.
        ENDIF.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD mark_as_complete.
    DATA: lt_result_headr TYPE TABLE FOR READ RESULT z_r_ptp_damageincidentheader,
          lt_fail_headr   TYPE RESPONSE FOR FAILED z_r_ptp_damageincidentheader,
          lt_repo_headr   TYPE RESPONSE FOR REPORTED z_r_ptp_damageincidentheader,
          lv_input_param  TYPE z_a_ptp_incidentcloseparam.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentstatus )  WITH CORRESPONDING #( keys )
    RESULT lt_result_headr
    FAILED lt_fail_headr.

    DELETE lt_result_headr WHERE incidentstatus = zif_ptp_damageincident=>gc_incident_status_3.

    IF lt_result_headr IS NOT INITIAL.
      LOOP AT keys INTO DATA(lv_key).
        lv_input_param = lv_key-%param. "Consider Only one record
      ENDLOOP.

      MODIFY ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
      ENTITY incheader
      UPDATE FIELDS ( incidentstatus useraction resolution incidentdetails )
      WITH VALUE #( FOR lx_key IN lt_result_headr ( %tky = lv_key-%tky
                                      useraction = TEXT-007 "'MarkasComplete'
                                      resolution = lv_input_param-resolution
                                      incidentdetails = lv_input_param-inc_details
                                      incidentstatus = zif_ptp_damageincident=>gc_incident_status_3 ) )
      FAILED lt_fail_headr.

      APPEND VALUE #( %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text     = TEXT-003
                             ) ) TO reported-incheader.
    ELSE.
      APPEND VALUE #( %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = TEXT-002
                             ) ) TO reported-incheader.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.
    DATA: lv_edit_flag   TYPE abp_behv_flag,
          lv_delete_flag TYPE abp_behv_flag,
          lv_close_flag  TYPE abp_behv_flag,
          lv_field_edit  TYPE abp_behv_flag,
          lv_item_modify TYPE abp_behv_flag,
          lv_submit_nxt  TYPE abp_behv_flag.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentstatus respperson createdby prevrespperson resppersonstatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_read_headr).

    IF lt_read_headr IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT lt_read_headr INTO DATA(lv_read_headr).
      lv_edit_flag   = if_abap_behv=>fc-o-disabled.
      lv_delete_flag = if_abap_behv=>fc-o-disabled.
      lv_close_flag  = if_abap_behv=>fc-o-enabled.
      lv_field_edit  = if_abap_behv=>fc-f-unrestricted.
      lv_item_modify = if_abap_behv=>fc-o-enabled.
      lv_submit_nxt = if_abap_behv=>fc-o-disabled.

      "Edit Button
      IF ( lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_1 AND lv_read_headr-createdby = sy-uname )
      OR ( lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_2 AND lv_read_headr-respperson = sy-uname ).
        lv_edit_flag = if_abap_behv=>fc-o-enabled.
      ENDIF.

      "Responsible Person Edit Fields
      IF lv_read_headr-createdby <> sy-uname.
        lv_field_edit = if_abap_behv=>fc-f-read_only.
        lv_item_modify = if_abap_behv=>fc-o-disabled.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Delete Button
      IF lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_1 AND lv_read_headr-createdby = sy-uname.
        lv_delete_flag = if_abap_behv=>fc-o-enabled.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Close
      IF lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_3.
        lv_close_flag = if_abap_behv=>fc-o-disabled.
        lv_item_modify = if_abap_behv=>fc-o-disabled.
      ENDIF.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      " Submit to Next
      IF ( lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_1 AND lv_read_headr-createdby = sy-uname )
      OR ( lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_2 AND lv_read_headr-respperson = sy-uname )
      OR ( lv_read_headr-incidentstatus = zif_ptp_damageincident=>gc_incident_status_2 AND lv_read_headr-resppersonstatus = zif_ptp_damageincident=>gc_incident_status_4 AND lv_read_headr-prevrespperson = sy-uname ).
        lv_submit_nxt = if_abap_behv=>fc-o-enabled.
      ENDIF.

      APPEND VALUE #(
                  %tky = lv_read_headr-%tky
                  %update = lv_edit_flag
                  %assoc-_item = lv_item_modify
                  %assoc-_vendoremail = lv_item_modify
                  %features-%delete = lv_delete_flag
                  %action-mark_as_complete = lv_close_flag
                  %action-submit_to_next = lv_submit_nxt
                  %field-priority = lv_field_edit
                  %field-incidenttype = lv_field_edit
                  %field-companycode = lv_field_edit
                  %field-purchaseorg = lv_field_edit
                  %field-purchasinggroup = lv_field_edit
                  %field-plant = lv_field_edit
                   )  TO result .
    ENDLOOP.
  ENDMETHOD.

  METHOD precheck_update.
  ENDMETHOD.

  METHOD precheck_delete.
    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentstatus ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_read_headr).

    DELETE lt_read_headr WHERE incidentstatus <> zif_ptp_damageincident=>gc_incident_status_3.

    LOOP AT lt_read_headr INTO DATA(lv_header).
      APPEND VALUE #( %tky = lv_header-%tky ) TO failed-incheader.

      APPEND VALUE #( %tky = lv_header-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = TEXT-004 ) ) TO reported-incheader.
    ENDLOOP.

  ENDMETHOD.

  METHOD submit_to_next.
    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentid incidentstatus respperson resppersonemail resppersonname ) WITH CORRESPONDING #( keys )
    RESULT DATA(lt_read_headr).

    LOOP AT lt_read_headr INTO DATA(lv_read_headr).
      IF lv_read_headr-respperson IS INITIAL.
        APPEND VALUE #( %tky = lv_read_headr-%tky ) TO failed-incheader.
        APPEND VALUE #( %tky = lv_read_headr-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-005 )
                        %element-respperson = if_abap_behv=>mk-on
         ) TO reported-incheader.
      ELSEIF lv_read_headr-respperson = sy-uname.
        APPEND VALUE #( %tky = lv_read_headr-%tky ) TO failed-incheader.
        APPEND VALUE #( %tky = lv_read_headr-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-006 )
                        %element-respperson = if_abap_behv=>mk-on
         ) TO reported-incheader.
      ELSE.
        zcl_ptp_damageworkflow=>submit_to_next_notify( iv_incident_header = lv_read_headr-%data ).
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    UPDATE FIELDS ( incidentstatus incidenttitle incidentdetails useraction resppersonstatus )
    WITH VALUE #( FOR lv_key IN keys ( %tky = lv_key-%tky
                                    incidentstatus = zif_ptp_damageincident=>gc_incident_status_2
                                    resppersonstatus = ''
                                    useraction = TEXT-008 "'SubmitToNext'
                                    incidenttitle = ''
                                    incidentdetails  = '' ) ).
  ENDMETHOD.

  METHOD advance_search.
    SELECT incidentid FROM z_r_ptp_damageincidentheader INTO TABLE @DATA(lt_read_headr).

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    result = VALUE #( FOR lv_entity IN lt_read_headr
                            ( %cid = keys[ 1 ]-%cid
                              %param = CORRESPONDING #( lv_entity ) ) ).
  ENDMETHOD.

  METHOD report_preview.
    DATA: lv_success        TYPE abap_bool,
          lv_message        TYPE string,
          lv_length         TYPE i,
          lv_print_out      TYPE z_a_ptp_damagereportpreview,
          lv_formoutput_pdf TYPE zprint_preview.

    DATA(lv_key) = keys[ 1 ].

    "Attachment
    zcl_ptp_dms_damage=>get_form_output(
      EXPORTING
        iv_incident   = lv_key-incidentid
  IMPORTING
    ev_formoutput_pdf = lv_formoutput_pdf
    ev_success    = lv_success
    ev_message    = lv_message
    ).

    lv_print_out = VALUE #( print_preview = lv_formoutput_pdf ).
    result = VALUE #( ( %tky = lv_key-%tky
                        %param = lv_print_out  ) ).
  ENDMETHOD.

  METHOD resppersonstatus.
    DATA: lt_reported       TYPE RESPONSE FOR REPORTED z_r_ptp_damageincidentheader.

    READ ENTITIES OF z_r_ptp_damageincidentheader IN LOCAL MODE
    ENTITY incheader
    FIELDS ( incidentstatus resppersonstatus respperson )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_incheaders).

    DELETE lt_incheaders WHERE incidentstatus <> zif_ptp_damageincident=>gc_incident_status_2
    OR resppersonstatus = zif_ptp_damageincident=>gc_incident_status_4
    OR respperson <> sy-uname.

    IF lt_incheaders IS NOT INITIAL.
      MODIFY ENTITIES OF  z_r_ptp_damageincidentheader IN LOCAL MODE
      ENTITY incheader
      UPDATE FIELDS ( resppersonstatus )
      WITH VALUE #( FOR lv_open IN lt_incheaders ( %tky = lv_open-%tky
                                                      resppersonstatus = zif_ptp_damageincident=>gc_incident_status_4 ) )
      REPORTED lt_reported.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_ptp_damageincidenthead DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_ptp_damageincidenthead IMPLEMENTATION.

  METHOD adjust_numbers.
    TYPES: BEGIN OF lty_helper_type,
             inc_id   TYPE zptp_inc_item-inc_id,
             max_item TYPE n LENGTH 6,
           END OF lty_helper_type.
    DATA: lv_max        TYPE lty_helper_type,
          lv_new_id     TYPE p VALUE 1,
          lv_max_id     TYPE p VALUE 0,
          lv_new_number TYPE znrlevel,
          lv_error_text TYPE string,
          lv_status     TYPE c.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Heder ID
    LOOP AT mapped-incheader REFERENCE INTO DATA(lv_incheader).
      TRY.
          cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = '1'
                                                        object = 'ZDINCNO'
                                              IMPORTING number = lv_new_number
                                                        returncode = DATA(lv_return) ).

        CATCH cx_root INTO DATA(lo_error).
          lv_error_text =  lo_error->get_text( ).
          lv_status = 'E'.
      ENDTRY.

      IF lv_status IS INITIAL.
        lv_incheader->incidentid = lv_new_number.
      ENDIF.
    ENDLOOP.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Item No
    SELECT inc_id, MAX( inc_item_no ) AS max_item FROM zptp_inc_item GROUP BY inc_id INTO TABLE @DATA(lt_maxitem).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT mapped-incitem REFERENCE INTO DATA(lv_incitem).
      READ TABLE lt_maxitem INTO lv_max WITH KEY inc_id = lv_incitem->%tmp-incidentid.

      IF sy-subrc = 0.
        IF lv_max_id <= lv_max-max_item.
          lv_max_id = lv_max-max_item.
        ENDIF.
        lv_new_id = lv_max_id + 1.
      ELSE.
        lv_new_id = lv_max_id + 1.
      ENDIF.
      lv_incitem->incidentid = lv_incitem->%tmp-incidentid.
      lv_incitem->itemno = lv_new_id.
      lv_max_id = lv_new_id.
    ENDLOOP.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Vendor Email
    LOOP AT mapped-vendoremail REFERENCE INTO DATA(lv_vendoremail).
      lv_vendoremail->incidentid = lv_vendoremail->%tmp-incidentid.
      lv_vendoremail->email = lv_vendoremail->%tmp-email.
    ENDLOOP.

  ENDMETHOD.

  METHOD save_modified.
    DATA: lt_changed      TYPE STANDARD TABLE OF z_r_ptp_damageincidentheader,
          lt_old_values   TYPE STANDARD TABLE OF z_r_ptp_damageincidentheader,
          lt_old_incident TYPE zptp_incidenthistory_t,
          lt_deletedid    TYPE zptp_incidenthistory_t,
          lt_updatedids   TYPE zptp_incidenthistory_t.

    "Header Update
    LOOP AT update-incheader INTO DATA(lv_incheader).
      IF lv_incheader-%control-incidenttitle = if_abap_behv=>mk-on
      OR lv_incheader-%control-incidentdetails = if_abap_behv=>mk-on
      OR lv_incheader-%control-resolution = if_abap_behv=>mk-on
        OR lv_incheader-%control-respteam = if_abap_behv=>mk-on
        OR lv_incheader-%control-respperson = if_abap_behv=>mk-on.
        APPEND CORRESPONDING #( lv_incheader ) TO lt_changed.
      ENDIF.

      APPEND CORRESPONDING #( lv_incheader ) TO lt_updatedids.
    ENDLOOP.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    "Status Update
    zcl_ptp_damageworkflow=>status_update_draft( it_stsdraft = lt_updatedids ).

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " LOG Table Update
    IF lt_changed IS NOT INITIAL.
      SELECT * FROM z_r_ptp_damageincidentheader
      FOR ALL ENTRIES IN @lt_changed WHERE incidentid = @lt_changed-incidentid
      INTO TABLE @lt_old_values.

      IF sy-subrc = 0.
        LOOP AT lt_old_values INTO DATA(lv_old).
          APPEND CORRESPONDING #( lv_old ) TO lt_old_incident.
        ENDLOOP.

        IF lt_old_incident IS NOT INITIAL.
          zcl_ptp_damageworkflow=>manage_history( it_history = lt_old_incident ).
        ENDIF.
      ENDIF.
    ENDIF.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " LOG Table Delete
    LOOP AT delete-incheader INTO DATA(lv_delete).
      APPEND CORRESPONDING #( lv_delete ) TO lt_deletedid.
    ENDLOOP.

    IF lt_deletedid IS NOT INITIAL.
      zcl_ptp_damageworkflow=>delete_history( it_deletedid = lt_deletedid ).
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
