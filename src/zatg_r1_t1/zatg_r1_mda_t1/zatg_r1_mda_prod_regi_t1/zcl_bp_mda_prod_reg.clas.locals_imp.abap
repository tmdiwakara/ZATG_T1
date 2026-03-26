CLASS lhc_prodreg DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    TYPES ltt_zmdastatus_ss TYPE TABLE OF z_i_mda_prodregstatus WITH KEY regstatus.
    TYPES: lty_helper_type TYPE TABLE OF z_i_ca_parameter WITH EMPTY KEY.

    METHODS updatealertdates
      IMPORTING
        it_params   TYPE lty_helper_type
      CHANGING
        ct_prod_reg TYPE z_r_mda_prod_reg.
    METHODS check_status_format
      IMPORTING
        iv_status    TYPE mmsta
        it_regstatus TYPE lhc_prodreg=>ltt_zmdastatus_ss
      EXPORTING
        ev_isvalid   TYPE boolean_flg.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR prodreg RESULT result.

    METHODS deleteuserinvalidrecords FOR MODIFY
      IMPORTING keys FOR ACTION prodreg~deleteuserinvalidrecords.

    METHODS loadexcelcontent_prodreginfo FOR MODIFY
      IMPORTING keys FOR ACTION prodreg~loadexcelcontent_prodreginfo.
    METHODS data_validation
      IMPORTING
        it_prod_reg TYPE zprodreg_s
      EXPORTING
        et_prodreg  TYPE z_r_mda_prod_reg.
    METHODS check_date_format
      IMPORTING
        iv_date_string TYPE zchar10
      EXPORTING
        ev_date_out    TYPE datum.

ENDCLASS.

CLASS lhc_prodreg IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD deleteuserinvalidrecords.
    DATA: lt_delete_keys TYPE TABLE FOR DELETE z_r_mda_prod_reg,
          lt_delete_file TYPE TABLE FOR DELETE z_c_ca_file_upload.

    SELECT material  FROM z_r_mda_prod_reg WHERE lastchangedby = @sy-uname AND recordstatus = @text-001 " 'Error'
    INTO TABLE @DATA(lt_delete_records).

    IF sy-subrc = 0.
      lt_delete_keys = VALUE #( FOR lv_delete IN lt_delete_records ( material = lv_delete-material ) ).

      MODIFY ENTITIES OF z_r_mda_prod_reg IN LOCAL MODE
      ENTITY prodreg
      DELETE FROM lt_delete_keys
      FAILED DATA(lt_delete_failed)
      REPORTED DATA(lt_delete_repo).
    ENDIF.

    "Delete File Record
    DATA(lv_sydate) = cl_abap_context_info=>get_system_date( ).

    SELECT fileid, ricefid FROM z_c_ca_file_upload
    WHERE lastchangedby = @sy-uname AND ricefid = @zcl_bp_mda_prod_reg=>gc_e0012_wricef
    AND lastchangedat < @lv_sydate
    INTO TABLE @DATA(lt_del_attachment).

    IF sy-subrc = 0 AND lt_del_attachment IS NOT INITIAL.
      lt_delete_file = VALUE #( FOR lv_del IN lt_del_attachment ( fileid = lv_del-fileid ricefid = lv_del-ricefid ) ).

      MODIFY ENTITIES OF z_c_ca_file_upload
      ENTITY file
      DELETE FROM lt_delete_file
      FAILED DATA(lt_del_failed)
      REPORTED DATA(lt_del_repo).
    ENDIF.

  ENDMETHOD.

  METHOD loadexcelcontent_prodreginfo.
    DATA: lt_create_records  TYPE TABLE FOR CREATE z_r_mda_prod_reg,
          lt_cost_master     TYPE STANDARD TABLE OF z_i_mda_prodcost,
          lt_update_records  TYPE TABLE FOR UPDATE z_r_mda_prod_reg,
          lt_reg_info_mapped TYPE RESPONSE FOR MAPPED z_r_mda_prod_reg,
          lt_reg_info_failed TYPE RESPONSE FOR FAILED z_r_mda_prod_reg,
          lt_reg_info_repo   TYPE RESPONSE FOR REPORTED z_r_mda_prod_reg,
          lt_prod_reg_infos  TYPE SORTED TABLE OF zprodreg_s WITH UNIQUE KEY material,
          lv_prodreg         TYPE z_r_mda_prod_reg,
          lt_clear_fields    TYPE STANDARD TABLE OF zfieldname WITH EMPTY KEY,
          lv_field_name      TYPE string,
          lv_matnr           TYPE matnr,
          lv_error_text      TYPE string.
    zcl_mda_prod_reg=>readexceldata(
      EXPORTING
        ricef_id         = keys[ 1 ]-%param-ricef_id
        file_id          = keys[ 1 ]-%param-file_id
        entity           = keys[ 1 ]-%param-entity
        ev_excel_cds = 'Z_I_MDA_PRODREG_EXCEL'
      IMPORTING
        e_prod_reg_info = lt_prod_reg_infos
        e_cost_master = lt_cost_master
        error_text = lv_error_text
    ).

    IF lt_prod_reg_infos IS  NOT INITIAL AND lv_error_text IS INITIAL.
      " Read parameter values for alert days

      SELECT * FROM z_i_ca_parameter          "#EC CI_ALL_FIELDS_NEEDED
        WHERE ricefid = @zcl_bp_mda_prod_reg=>gc_e0012_wricef
          AND propseq = '0001'
          AND actioncode IN (
            'KSA_EARLY_ALERT_DAYS', 'KUWAIT_EARLY_ALERT_DAYS',
            'BAHRAIN_EARLY_ALERT_DAYS', 'QATAR_EARLY_ALERT_DAYS',
            'OMAN_EARLY_ALERT_DAYS', 'UAE_EARLY_ALERT_DAYS'
          )
        INTO TABLE @DATA(lt_paramvalue).

      IF sy-subrc = 0.
        DATA(lv_param) = lt_paramvalue.
      ENDIF.

      SELECT *
        FROM @lt_prod_reg_infos AS ls_excel_data
        LEFT OUTER JOIN i_product AS ls_product ON ( ls_excel_data~material = ls_product~product OR ls_excel_data~material = ls_product~productexternalid )
        WHERE NOT EXISTS (
          SELECT 1
            FROM z_r_mda_prod_reg AS ls_saved
            WHERE ( ls_saved~material = ls_excel_data~material OR ls_saved~productexternalid = ls_excel_data~material )
        ) AND ls_excel_data~material IS NOT INITIAL
        INTO TABLE @DATA(lt_create).

      IF sy-subrc = 0 AND lt_create IS NOT INITIAL.
        LOOP AT lt_create ASSIGNING FIELD-SYMBOL(<lf_prod_group_create>).
          IF <lf_prod_group_create>-ls_product-product IS NOT INITIAL.
            <lf_prod_group_create>-ls_excel_data-material = <lf_prod_group_create>-ls_product-product.

            me->data_validation(
              EXPORTING
                it_prod_reg = <lf_prod_group_create>-ls_excel_data
              IMPORTING
                et_prodreg = lv_prodreg
            ).
          ELSE.
            me->data_validation(
                EXPORTING
                    it_prod_reg = <lf_prod_group_create>-ls_excel_data
                IMPORTING
                    et_prodreg = lv_prodreg
            ).

            lv_prodreg-recordstatus = TEXT-001." 'Error'.

            FIND TEXT-002 IN <lf_prod_group_create>-ls_excel_data-material. "'ERROR in Material'
            IF sy-subrc <> 0.
              lv_matnr = lv_prodreg-material.
              lv_prodreg-material_e = |{ TEXT-002 }: { <lf_prod_group_create>-ls_excel_data-material }|.
            ELSE.
              SPLIT lv_prodreg-material AT ':' INTO DATA(lv_prefix) lv_matnr.
              lv_matnr = COND string( WHEN lv_matnr IS NOT INITIAL THEN lv_matnr ).

              lv_prodreg-material_e = |{ <lf_prod_group_create>-ls_excel_data-material }|.
            ENDIF.
            lv_prodreg-material = |{ lv_matnr ALPHA = IN }|.
          ENDIF.

          me->updatealertdates(
            EXPORTING
              it_params   = lt_paramvalue
            CHANGING
              ct_prod_reg = lv_prodreg
          ).

          APPEND INITIAL LINE TO lt_create_records ASSIGNING FIELD-SYMBOL(<lf_create_record>).
          <lf_create_record> = CORRESPONDING #( lv_prodreg CHANGING CONTROL ).
          <lf_create_record>-%cid = sy-tabix.
        ENDLOOP.

        MODIFY ENTITIES OF z_r_mda_prod_reg IN LOCAL MODE
        ENTITY prodreg
        CREATE FROM lt_create_records
        MAPPED lt_reg_info_mapped
        FAILED lt_reg_info_failed
        REPORTED lt_reg_info_repo.
      ENDIF.

      "Update Exiting Records
      SELECT * FROM @lt_prod_reg_infos AS ls_excel_data
          INNER JOIN z_r_mda_prod_reg AS ls_saved ON ( ls_excel_data~material = ls_saved~material OR ls_excel_data~material = ls_saved~productexternalid )
      INTO TABLE @DATA(lt_update).

      IF sy-subrc = 0 AND lt_update IS NOT INITIAL.
        lt_clear_fields = VALUE #(
    ( 'Material_E' )
    ( 'KSASpecificValiditySABERSASO_E' )
    ( 'KSASpecificValidityGSO_E' )
    ( 'KSASpecificValiditySFDA_E' )
    ( 'KuwaitSpecificValidityMOH_E' )
    ( 'KuwaitSpecificValidityPAI_E' )
    ( 'BahrainSpecificValidityMOH_E' )
    ( 'QatarSpecificValidityQOS_E' )
    ( 'OmanSpecificValidityMQC_E' )
    ( 'UAESpecificValidityDM_E' )
    ( 'UAESpecificValidityMoIAT_E' )
    ( 'PCStartDate_E' )
    ( 'PCEndDate_E' )
    ( 'TestReportStartDate_E' )
    ( 'TestReportEndDate_E' )
    ( 'KSARegistrationStatusSABERSA_E' )
    ( 'KSARegistrationStatusGSO_E' )
    ( 'KSARegistrationStatusSFDA_E' )
    ( 'KuwaitMOHRegistrationStatus_E' )
    ( 'KuwaitPAIRegistrationStatus_E' )
    ( 'BahrainMOHRegistrationStatus_E' )
    ( 'QatarQOSRegistrationStatus_E' )
    ( 'OmanMQCRegistrationStatus_E' )
    ( 'UAEDMRegistrationStatus_E' )
    ( 'UAEMoIATRegistrationStatus_E' )
  ).

        LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<lf_prod_group_update>).
          <lf_prod_group_update>-ls_excel_data-material = <lf_prod_group_update>-ls_saved-material.

          me->data_validation(
            EXPORTING
              it_prod_reg = <lf_prod_group_update>-ls_excel_data
            IMPORTING
              et_prodreg = lv_prodreg
          ).

          me->updatealertdates(
            EXPORTING
              it_params   = lt_paramvalue
            CHANGING
              ct_prod_reg = lv_prodreg
          ).

          IF <lf_prod_group_update>-ls_saved-productexternalid IS INITIAL.
            lv_prodreg-recordstatus = TEXT-001." 'Error'.
            lv_prodreg-material_e = 'SAME'.
          ENDIF.

          APPEND INITIAL LINE TO lt_update_records ASSIGNING FIELD-SYMBOL(<lf_update_record>).
          <lf_update_record> = CORRESPONDING #( lv_prodreg CHANGING CONTROL ).

          LOOP AT lt_clear_fields INTO lv_field_name.
            ASSIGN COMPONENT lv_field_name OF STRUCTURE <lf_update_record>-%data TO FIELD-SYMBOL(<lf_error_val>).
            ASSIGN COMPONENT lv_field_name OF STRUCTURE <lf_update_record>-%control TO FIELD-SYMBOL(<lf_ctrl>).
            IF <lf_ctrl> IS ASSIGNED.
              IF <lf_error_val> = 'SAME'.
                <lf_ctrl> = if_abap_behv=>mk-off.
              ELSE.
                <lf_ctrl> = if_abap_behv=>mk-on.
              ENDIF.
            ENDIF.
          ENDLOOP.

        ENDLOOP.

        MODIFY ENTITIES OF z_r_mda_prod_reg IN LOCAL MODE
        ENTITY prodreg
        UPDATE FROM lt_update_records
        MAPPED lt_reg_info_mapped
        FAILED lt_reg_info_failed
        REPORTED lt_reg_info_repo.
      ELSEIF lv_error_text IS NOT INITIAL.
        APPEND VALUE #(
            %msg = new_message(
               id = 'ZATG_MDM'
               number = '008'
               severity = if_abap_behv_message=>severity-error
               v1 = lv_error_text ) ) TO reported-prodreg.

      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD data_validation.
    DATA: lv_date_out      TYPE datum,
          lt_date_fields   TYPE STANDARD TABLE OF zfieldname WITH EMPTY KEY,
          lt_status_fields TYPE STANDARD TABLE OF zfieldname WITH EMPTY KEY,
          lv_field         TYPE c LENGTH 40,
          lv_prodreg       TYPE z_r_mda_prod_reg,
          lv_mmsta_out     TYPE boolean_flg,
          lt_prodstatuses  TYPE ltt_zmdastatus_ss,
          lv_status_mmsta  TYPE mmsta,
          lv_field_e       TYPE string.

    " Initialize output structure
    lv_prodreg = CORRESPONDING #( it_prod_reg ).
    lv_prodreg-recordstatus = TEXT-000.

    " List of date fields to validate
    lt_date_fields = VALUE #(
      ( 'ksaspecificvaliditysabersaso' )
      ( 'ksaspecificvaliditygso' )
      ( 'ksaspecificvaliditysfda' )
      ( 'kuwaitspecificvaliditymoh' )
      ( 'kuwaitspecificvaliditypai' )
      ( 'bahrainspecificvaliditymoh' )
      ( 'qatarspecificvalidityqos' )
      ( 'omanspecificvaliditymqc' )
      ( 'uaespecificvaliditydm' )
      ( 'uaespecificvaliditymoiat' )
      ( 'pcstartdate' )
      ( 'pcenddate' )
      ( 'testreportstartdate' )
      ( 'testreportenddate' )
    ).

    LOOP AT lt_date_fields INTO lv_field.
      lv_field_e = |{ lv_field }_e|.

      ASSIGN COMPONENT lv_field OF STRUCTURE it_prod_reg TO FIELD-SYMBOL(<lf_dats_input>).
      ASSIGN COMPONENT lv_field OF STRUCTURE lv_prodreg TO FIELD-SYMBOL(<lf_dats_output>).
      ASSIGN COMPONENT lv_field_e OF STRUCTURE lv_prodreg TO FIELD-SYMBOL(<lf_dats_error>).

      IF <lf_dats_input> IS ASSIGNED AND <lf_dats_input> IS NOT INITIAL.
        me->check_date_format(
          EXPORTING
            iv_date_string = <lf_dats_input>
          IMPORTING
            ev_date_out    = lv_date_out
        ).

        IF lv_date_out IS INITIAL.
          lv_prodreg-recordstatus = TEXT-001." 'Error'.
          FIND TEXT-003 IN <lf_dats_input>. "'ERROR in D'
          IF sy-subrc <> 0.
            <lf_dats_error> = |{ TEXT-005 }: { <lf_dats_input> }; { TEXT-006 }|. "ERROR in Date "Use Date format YYYYMMDD
          ELSE.
            <lf_dats_error> = 'SAME'.
          ENDIF.
        ELSE.
          <lf_dats_error> = ''. "Clear Error Information
        ENDIF.
        <lf_dats_output> = lv_date_out.
      ENDIF.
    ENDLOOP.

    " Registration Status Validate

    " List of Registration Status fields
    lt_status_fields = VALUE #(
    ( 'KSARegistrationStatusSABERSA' )
    ( 'KSARegistrationStatusGSO' )
    ( 'KSARegistrationStatusSFDA' )
    ( 'KuwaitMOHRegistrationStatus' )
    ( 'KuwaitPAIRegistrationStatus' )
    ( 'BahrainMOHRegistrationStatus' )
    ( 'QatarQOSRegistrationStatus' )
    ( 'OmanMQCRegistrationStatus' )
    ( 'UAEDMRegistrationStatus' )
    ( 'UAEMoIATRegistrationStatus' )
    ).

    SELECT regstatus FROM z_i_mda_prodregstatus WHERE regstatus IS NOT INITIAL INTO TABLE @lt_prodstatuses.

    IF sy-subrc = 0.
      LOOP AT lt_status_fields INTO lv_field.
        CLEAR lv_status_mmsta.

        lv_field_e = |{ lv_field }_e|.

        ASSIGN COMPONENT lv_field OF STRUCTURE it_prod_reg TO FIELD-SYMBOL(<lf_mmsta_input>).
        ASSIGN COMPONENT lv_field OF STRUCTURE lv_prodreg TO FIELD-SYMBOL(<lf_mmsta_output>).
        ASSIGN COMPONENT lv_field_e OF STRUCTURE lv_prodreg TO FIELD-SYMBOL(<lf_mmsta_error>).

        IF <lf_mmsta_input> IS ASSIGNED AND <lf_mmsta_output> IS NOT INITIAL.
          lv_status_mmsta = <lf_mmsta_input>.

          IF lv_status_mmsta = <lf_mmsta_input>.
            me->check_status_format(
              EXPORTING
                iv_status = lv_status_mmsta
                it_regstatus = lt_prodstatuses
              IMPORTING
                ev_isvalid    = lv_mmsta_out
            ).
          ELSE.
            lv_mmsta_out = abap_false.
          ENDIF.

          IF lv_mmsta_out = abap_false.
            lv_prodreg-recordstatus = TEXT-001." 'Error'.

            FIND 'ER' IN <lf_mmsta_input>.
            IF sy-subrc <> 0.
              <lf_mmsta_error> = |{ TEXT-004 }: { <lf_mmsta_input> }|. "ERROR in Status
            ELSE.
              <lf_mmsta_error> = 'SAME'.
            ENDIF.
          ELSE.
            <lf_mmsta_error> = ''. "Clear error information
          ENDIF.
        ENDIF.
      ENDLOOP.
    ENDIF.

    et_prodreg = lv_prodreg.

  ENDMETHOD.


  METHOD updatealertdates.
    LOOP AT it_params ASSIGNING FIELD-SYMBOL(<lf_param>).
      CASE <lf_param>-actioncode.
        WHEN 'KSA_EARLY_ALERT_DAYS'.
          ct_prod_reg-ksaalertsaber = ct_prod_reg-ksaspecificvaliditysabersaso - <lf_param>-propertyval1.
          ct_prod_reg-ksaalertgso   = ct_prod_reg-ksaspecificvaliditygso - <lf_param>-propertyval2.
          ct_prod_reg-ksaalertsfda  = ct_prod_reg-ksaspecificvaliditysfda - <lf_param>-propertyval3.
        WHEN 'KUWAIT_EARLY_ALERT_DAYS'.
          ct_prod_reg-kuwaitalertmoh = ct_prod_reg-kuwaitspecificvaliditymoh - <lf_param>-propertyval1.
          ct_prod_reg-kuwaitalertpai = ct_prod_reg-kuwaitspecificvaliditypai - <lf_param>-propertyval2.
        WHEN 'BAHRAIN_EARLY_ALERT_DAYS'.
          ct_prod_reg-bahrainalertmoh = ct_prod_reg-bahrainspecificvaliditymoh - <lf_param>-propertyval1.
        WHEN 'QATAR_EARLY_ALERT_DAYS'.
          ct_prod_reg-qataralertqas = ct_prod_reg-qatarspecificvalidityqos - <lf_param>-propertyval1.
        WHEN 'OMAN_EARLY_ALERT_DAYS'.
          ct_prod_reg-omanalertmqc = ct_prod_reg-omanspecificvaliditymqc - <lf_param>-propertyval1.
        WHEN 'UAE_EARLY_ALERT_DAYS'.
          ct_prod_reg-uaealertdm    = ct_prod_reg-uaespecificvaliditydm - <lf_param>-propertyval1.
          ct_prod_reg-uaealertmoiat = ct_prod_reg-uaespecificvaliditymoiat - <lf_param>-propertyval2.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.


  METHOD check_date_format.
    DATA: lv_patterns TYPE STANDARD TABLE OF string WITH EMPTY KEY,
          lv_pattern  TYPE string,
          lo_regex    TYPE REF TO cl_abap_regex,
          lo_matcher  TYPE REF TO cl_abap_matcher,
          lv_day      TYPE string,
          lv_month    TYPE string,
          lv_year     TYPE string.

    ev_date_out = '00000000'.

    IF iv_date_string IS INITIAL.
      RETURN.
    ENDIF.

    " Define supported patterns
    APPEND '^\d{4}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])$' TO lv_patterns.     " YYYYMMDD
    APPEND '^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$' TO lv_patterns.   " YYYY-MM-DD
    APPEND '^(0[1-9]|[12][0-9]|3[01])/(0[1-9]|1[0-2])/([0-9]{4})$' TO lv_patterns. " DD/MM/YYYY
    APPEND '^(0[1-9]|[12][0-9]|3[01])(0[1-9]|1[0-2])\d{4}$' TO lv_patterns.  " DDMMYYYY


    LOOP AT lv_patterns INTO lv_pattern.
      TRY.
          lo_regex = cl_abap_regex=>create_pcre( pattern = lv_pattern ).
          lo_matcher = lo_regex->create_matcher( text = iv_date_string ).

          IF lo_matcher->match( ) = abap_true.
            CASE sy-tabix.
              WHEN 1. " YYYYMMDD
                ev_date_out = iv_date_string.
              WHEN 2. " YYYY-MM-DD
                SPLIT iv_date_string AT '-' INTO lv_year lv_month lv_day.
                CONCATENATE lv_year lv_month lv_day INTO ev_date_out.
              WHEN 3. " DD/MM/YYYY
                SPLIT iv_date_string AT '/' INTO lv_day lv_month lv_year.
                CONCATENATE lv_year lv_month lv_day INTO ev_date_out.
              WHEN 4. "DDMMYYYY
                CONCATENATE iv_date_string+4(4) iv_date_string+2(2) iv_date_string+0(2) INTO ev_date_out.
            ENDCASE.
            EXIT. " Exit loop once a match is found
          ENDIF.

        CATCH cx_sy_invalid_regex INTO DATA(lx_error).
          " Optional: log error
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.


  METHOD check_status_format.
    READ TABLE it_regstatus WITH TABLE KEY regstatus = iv_status TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      ev_isvalid = abap_true.
    ELSE.
      ev_isvalid = abap_false.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_z_r_mda_prod_reg DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_z_r_mda_prod_reg IMPLEMENTATION.

  METHOD save_modified.
    DATA: lv_create_error_count TYPE int8,
          lv_create_pass_count  TYPE int8,
          lv_update_error_count TYPE int8,
          lv_update_pass_count  TYPE int8.

    IF create-prodreg IS NOT INITIAL.
      LOOP AT create-prodreg ASSIGNING FIELD-SYMBOL(<lf_create>).
        IF <lf_create>-recordstatus = TEXT-001.
          lv_create_error_count += 1.
        ELSEIF <lf_create>-recordstatus = TEXT-000.
          lv_create_pass_count += 1.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF update-prodreg IS NOT INITIAL.
      LOOP AT update-prodreg ASSIGNING FIELD-SYMBOL(<lf_update>).
        IF <lf_update>-recordstatus = TEXT-001." 'Error'
          lv_update_error_count += 1.
        ELSEIF <lf_update>-recordstatus = TEXT-000.
          lv_update_pass_count += 1.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF lv_create_pass_count = 0 AND lv_create_error_count = 0 AND lv_update_pass_count = 0 AND lv_update_error_count = 0.
      APPEND VALUE #(
      %msg = new_message(
         id = 'ZATG_MDM'
         number = '049'
         severity = if_abap_behv_message=>severity-error ) ) TO reported-prodreg.

    ELSE.
      DATA(lv_text_v1) = |CREATE_PASS={ lv_create_pass_count },|.
      DATA(lv_text_v2) = |CREATE_FAILED={ lv_create_error_count },|.
      DATA(lv_text_v3) = |UPDATE_PASS={ lv_update_pass_count },|.
      DATA(lv_text_v4) = |UPDATE_FAILED={ lv_update_error_count }|.

      APPEND VALUE #(
          %msg = new_message(
             id = 'ZATG_MDM'
             number = '008'
             severity = if_abap_behv_message=>severity-information
             v1 = lv_text_v1
             v2 = lv_text_v2
             v3 = lv_text_v3
             v4 = lv_text_v4 ) ) TO reported-prodreg.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
