CLASS zcl_mda_apj_ssn_update DEFINITION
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

    CLASS-DATA mo_log TYPE REF TO zcl_mda_applog.

ENDCLASS.



CLASS zcl_mda_apj_ssn_update IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
*    " Below Parameters Are For Testing Only
*    " Return the supported selection parameters here
*    et_parameter_def = VALUE #(
*      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_ati
*        kind = if_apj_dt_exec_object=>parameter
*        datatype = 'C' length = 1
*        param_text = zcl_atg_mdm_constants=>gc_mda_w0001_property_text-p_ati
*        checkbox_ind = abap_true
*        changeable_ind = abap_true )
*      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_oun
*        kind = if_apj_dt_exec_object=>parameter
*        datatype = 'C' length = 1
*        param_text = zcl_atg_mdm_constants=>gc_mda_w0001_property_text-p_oun
*        checkbox_ind = abap_true
*        changeable_ind = abap_true )
*      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_bea
*        kind = if_apj_dt_exec_object=>parameter
*        datatype = 'C' length = 1
*        param_text = zcl_atg_mdm_constants=>gc_mda_w0001_property_text-p_bea
*        checkbox_ind = abap_true
*        changeable_ind = abap_true )
*
*    ).
*    " Below Parameters Are For Testing Only
*    " Return the default parameters values here
*    et_parameter_val = VALUE #(
*      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_ati
*        kind = if_apj_dt_exec_object=>parameter
*        sign = 'I'
*        option = 'EQ'
*        low = '' )
*      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_oun
*        kind = if_apj_dt_exec_object=>parameter
*        sign = 'I'
*        option = 'EQ'
*        low = '' )
*      ( selname = zcl_atg_mdm_constants=>gc_mda_w0001_property-p_bea
*        kind = if_apj_dt_exec_object=>parameter
*        sign = 'I'
*        option = 'EQ'
*        low = '' )
*
*    ).
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.

    DATA: lv_department TYPE string.
    DATA: lv_message_text TYPE string.


    " Started Syncing Job
    mo_log = NEW zcl_mda_applog( io_object =
                             zcl_atg_mdm_constants=>gc_mda_w0001_appl_log-logger io_subobject = zcl_atg_mdm_constants=>gc_mda_w0001_appl_log-sublog  ).

    MESSAGE e075(zatg_ppm) INTO lv_message_text.
    mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

    SELECT SINGLE * FROM zca_parameter WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND action_code = 'PROC_STATUS' INTO @DATA(ls_proc_status).

    IF sy-subrc <> 0.
      mo_log->save_text_log( iv_text = |{ TEXT-000 } | iv_severity = 'E' ).
      RETURN.
    ENDIF.

    SELECT SINGLE * FROM zca_parameter WHERE ricef_id = @zcl_atg_mdm_constants=>gc_mda_w0001 AND action_code = 'UPDATE_STATUS' INTO @DATA(ls_upd_status).

    IF sy-subrc <> 0.
      mo_log->save_text_log( iv_text = |{ TEXT-001 } | iv_severity = 'E' ).
      RETURN.
    ENDIF.


    SELECT DISTINCT uploadid  AS uploadid
    FROM z_r_mda_material_season
    WHERE
          processingstatus =  @ls_proc_status-property_val2 AND
          seasonupdatestatus = @ls_upd_status-property_val1
    GROUP BY uploadid
    INTO TABLE @DATA(lt_season).


    IF sy-subrc = 0.
      LOOP AT lt_season INTO DATA(ls_season).

        MESSAGE e076(zatg_ppm) WITH ls_season-uploadid INTO lv_message_text.
        mo_log->save_text_log( iv_text = lv_message_text iv_severity = 'I' ).

        zcl_mda_season_update=>get_instance( )->update_season(
           EXPORTING
             iv_upload_id = ls_season-uploadid
           IMPORTING
             et_return   = DATA(lt_return)
         ).
        "COMMIT WORK.

        LOOP AT lt_return INTO DATA(ls_return).
          IF ls_return-('TYPE') = 'E'.
            mo_log->save_text_log( iv_text = CONV #( ls_return-('MESSAGE') ) iv_severity = 'E' ).
          ELSEIF ls_return-('TYPE') = 'W'.
            mo_log->save_text_log( iv_text = CONV #( ls_return-('MESSAGE') ) iv_severity = 'W' ).
          ELSE.
            mo_log->save_text_log( iv_text = CONV #( ls_return-('MESSAGE') ) iv_severity = 'I' ).
          ENDIF.
        ENDLOOP.
      ENDLOOP.
    ENDIF.

    MESSAGE e078(zatg_ppm) INTO lv_message_text.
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


  METHOD if_oo_adt_classrun~main.
    "For Testing Only

    DATA: lo_job TYPE REF TO if_apj_rt_exec_object.
    lo_job = NEW zcl_mda_apj_ssn_update( ).

    TRY.
        lo_job->execute( it_parameters = VALUE #(  ) ).
      CATCH     cx_apj_rt_content INTO DATA(lx_exception).
        DATA(lv_error_message) = lx_exception->get_text( ).
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
