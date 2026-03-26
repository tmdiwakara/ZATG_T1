CLASS zcl_mda_apj_ssn_approve DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_apj_dt_exec_object .
    INTERFACES if_apj_rt_exec_object .
    INTERFACES  if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS get_parameter IMPORTING it_params          TYPE if_apj_rt_exec_object=>tt_templ_val
                                    iv_department      TYPE string
                          EXPORTING
                                    VALUE(ev_checkbox) TYPE abap_bool  ..
    METHODS call_wf IMPORTING
                      iv_department TYPE string
                    .
    CLASS-DATA mo_log TYPE REF TO zcl_mda_applog.

ENDCLASS.



CLASS ZCL_MDA_APJ_SSN_APPROVE IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
    " Below Parameters Are For Testing Only
    " Return the supported selection parameters here
    et_parameter_def = VALUE #(
      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_ati
        kind = if_apj_dt_exec_object=>parameter
        datatype = 'C' length = 1
        param_text = zcl_atg_mdm_constants=>gc_mda_w0001_property_text-p_ati
        checkbox_ind = abap_true
        changeable_ind = abap_true )
      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_oun
        kind = if_apj_dt_exec_object=>parameter
        datatype = 'C' length = 1
        param_text = zcl_atg_mdm_constants=>gc_mda_w0001_property_text-p_oun
        checkbox_ind = abap_true
        changeable_ind = abap_true )
      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_bea
        kind = if_apj_dt_exec_object=>parameter
        datatype = 'C' length = 1
        param_text = zcl_atg_mdm_constants=>gc_mda_w0001_property_text-p_bea
        checkbox_ind = abap_true
        changeable_ind = abap_true )

    ).
    " Below Parameters Are For Testing Only
    " Return the default parameters values here
    et_parameter_val = VALUE #(
      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_ati
        kind = if_apj_dt_exec_object=>parameter
        sign = 'I'
        option = 'EQ'
        low = '' )
      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_oun
        kind = if_apj_dt_exec_object=>parameter
        sign = 'I'
        option = 'EQ'
        low = '' )
      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_bea
        kind = if_apj_dt_exec_object=>parameter
        sign = 'I'
        option = 'EQ'
        low = '' )

    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    DATA: lv_department TYPE string.
    DATA: lv_message_text TYPE string.
    DATA: lv_dept_pref TYPE string .


    " Started Syncing Job
*    mo_log = NEW zcl_mda_applog( io_object =
*                             zcl_atg_mdm_constants=>gc_mda_w0001_appl_log-logger io_subobject = zcl_atg_mdm_constants=>gc_mda_w0001_appl_log-sublog  ).

    mo_log = NEW zcl_mda_applog( io_object =
                          'ZMDA_W_W0001' io_subobject = 'JOB_SN_APPROVE'  ).

    get_parameter( EXPORTING it_params = it_parameters iv_department = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_ati
                   IMPORTING ev_checkbox = DATA(lv_ati_checked) ).

    get_parameter( EXPORTING it_params = it_parameters iv_department = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_oun
                   IMPORTING ev_checkbox = DATA(lv_oun_checked) ).

    get_parameter( EXPORTING it_params = it_parameters iv_department = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_bea
                   IMPORTING ev_checkbox = DATA(lv_bea_checked) ).

    IF lv_ati_checked = abap_false AND
       lv_oun_checked = abap_false AND
       lv_bea_checked = abap_false.

      lv_oun_checked = abap_true.

    ENDIF.

    MESSAGE e069(zatg_ppm) INTO lv_message_text.
    mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

    SELECT *
    FROM zca_parameter
    WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND
          action_code = 'DEPARTMENT'
    INTO TABLE @DATA(lt_dept_mapping).


    IF sy-subrc <> 0.
      mo_log->save_text_log( iv_text = |{ TEXT-000 } | iv_severity = 'E' ).
      RETURN.
    ENDIF.


    IF lv_ati_checked = abap_true.
      lv_dept_pref = 'ATI'.
      LOOP AT lt_dept_mapping INTO DATA(ls_dept_mapping).

        lv_department = ls_dept_mapping-property_val1.
        EXIT.
      ENDLOOP.

      MESSAGE e070(zatg_ppm) WITH lv_dept_pref  INTO lv_message_text.
      mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

      call_wf( iv_department = lv_department ).

      MESSAGE e072(zatg_ppm) WITH lv_dept_pref  INTO lv_message_text.
      mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

    ENDIF.

    IF lv_oun_checked = abap_true.
      lv_dept_pref = 'OUN'.
      LOOP AT lt_dept_mapping INTO ls_dept_mapping.
        lv_department = ls_dept_mapping-property_val2.
        EXIT.
      ENDLOOP.

      MESSAGE e070(zatg_ppm) WITH lv_dept_pref  INTO lv_message_text.
      mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

      call_wf( iv_department = lv_department ).

      MESSAGE e072(zatg_ppm) WITH lv_dept_pref  INTO lv_message_text.
      mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).
    ENDIF.
    IF lv_bea_checked = abap_true.
      lv_dept_pref = 'BEU'.
      LOOP AT lt_dept_mapping INTO ls_dept_mapping.
        lv_department = ls_dept_mapping-property_val3.
        EXIT.
      ENDLOOP.

      MESSAGE e070(zatg_ppm) WITH lv_dept_pref  INTO lv_message_text.
      mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

      call_wf( iv_department = lv_department ).

      MESSAGE e072(zatg_ppm) WITH lv_dept_pref  INTO lv_message_text.
      mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).
    ENDIF.

    MESSAGE e074(zatg_ppm)  INTO lv_message_text.
    mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).


  ENDMETHOD.


  METHOD get_parameter.

    LOOP AT it_params INTO DATA(ls_parameter).
      CASE ls_parameter-selname.
        WHEN iv_department.
          ev_checkbox = ls_parameter-low.

      ENDCASE.
    ENDLOOP.

  ENDMETHOD.


  METHOD call_wf.

    DATA: lv_message_text TYPE string.

    SELECT DISTINCT uploadid  AS uploadid
    FROM z_r_mda_material_season
    WHERE department = @iv_department AND
          ( processingstatus IS INITIAL OR processingstatus IS NULL )
    GROUP BY uploadid
    INTO TABLE @DATA(lt_season).

    IF sy-subrc = 0.
      LOOP AT lt_season INTO DATA(ls_season).
        MESSAGE e071(zatg_ppm) WITH ls_season-uploadid INTO lv_message_text.
        mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

        zcl_mda_season_wf_event_trigr=>trigger_event(
           EXPORTING
             iv_upload_id = ls_season-uploadid
             iv_commit = abap_true
         ).
        "commit work.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

    DATA: lo_job TYPE REF TO if_apj_rt_exec_object.
    lo_job = NEW zcl_mda_apj_ssn_approve( ).
    TRY.
        lo_job->execute( it_parameters = VALUE #(  ) ).
      CATCH     cx_apj_rt_content INTO DATA(lx_exception).
        DATA(lv_error_message) = lx_exception->get_text( ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
