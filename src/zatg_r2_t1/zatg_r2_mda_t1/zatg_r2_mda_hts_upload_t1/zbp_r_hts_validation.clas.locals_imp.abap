CLASS lsc_z_r_hts_validation DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PUBLIC SECTION.
    CLASS-DATA gv_mode TYPE char02 VALUE 'I'.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_hts_validation IMPLEMENTATION.

  METHOD save_modified.

    DATA:
      lv_job_template_name TYPE cl_apj_rt_api=>ty_template_name
        VALUE 'Z_MDA_HTS_IMIDIATE_JOB_TEMPLATE',
      ls_job_parameter     TYPE cl_apj_rt_api=>ty_job_parameter_value,
      lt_job_parameter     TYPE cl_apj_rt_api=>tt_job_parameter_value,
      ls_value_range       TYPE cl_apj_rt_api=>ty_value_range,
      ls_job_start_info    TYPE cl_apj_rt_api=>ty_start_info,
      lv_job_name          TYPE cl_apj_rt_api=>ty_jobname,
      lv_job_count         TYPE cl_apj_rt_api=>ty_jobcount,
      lt_param type IF_APJ_DT_EXEC_OBJECT=>TT_TEMPL_VAL,
      lv_job_text type cl_apj_rt_api=>TY_JOB_TEXT value 'HTS Code Sync with Uploads'.

      if gv_mode eq 'I'.
        return.
      endif.

    ls_job_parameter-name = 'P_MODE'.
    APPEND INITIAL LINE TO ls_job_parameter-t_value ASSIGNING FIELD-SYMBOL(<lf_para>).
    <lf_para>-option = 'EQ'.
    <lf_para>-sign = 'I'.
    <lf_para>-low = gv_mode.


    if gv_mode eq 'A'.
      lv_job_text = |HTS Code Sync with Uploads with Amendments|.
    endif.

    gv_mode = 'I'.

    APPEND ls_job_parameter to lt_job_parameter.

    ls_job_start_info-start_immediately = abap_true.
    " schedule job
    TRY.
        cl_apj_rt_api=>schedule_job(
          EXPORTING
            iv_job_template_name   = lv_job_template_name
            iv_job_text            = lv_job_text
            is_start_info          = ls_job_start_info
            it_job_parameter_value = lt_job_parameter " built during action implemention
          IMPORTING
            ev_jobname             = lv_job_name
            ev_jobcount            = lv_job_count ).
      CATCH cx_apj_rt.
        "handle exception
    ENDTRY.

    .
*         DATA : lo_job_run type REF TO zcl_mda_hts_imidiate_job_run.
*       lo_job_run = new zcl_mda_hts_imidiate_job_run(  ).
*       DATA : out TYPE REF TO if_oo_adt_classrun_out.
*        lo_job_run->if_oo_adt_classrun~main( out = out  ).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_HtsValidation DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR HtsValidation RESULT result.
    METHODS read_excel_file FOR MODIFY
      IMPORTING keys FOR ACTION htsvalidation~read_excel_file RESULT result.

ENDCLASS.

CLASS lhc_HtsValidation IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD read_excel_file.

    DATA : lo_fff TYPE REF TO lsc_z_r_hts_validation.
    DATA: lv_file_info       TYPE z_r_ca_file_upload,
          lt_excel_uploads   TYPE zcl_mda_htscode_upl=>gtt_upload,
          lt_hts_data        TYPE TABLE FOR CREATE z_c_hts_validation,
          lt_hts_create_data TYPE TABLE FOR CREATE z_c_hts_validation,
          lt_hts_update_data TYPE TABLE FOR UPDATE z_c_hts_validation,
          lt_return_result   TYPE zcl_mda_htscode_upl=>gtt_return_result,
          lv_error_occured   TYPE abap_boolean,
          lt_delete_file     TYPE TABLE FOR DELETE z_c_ca_file_upload.
    DATA lv_input_string  TYPE string.
    DATA lv_hash_string  TYPE string. " Or xstring depending on need

    TYPES : BEGIN OF lty_hash,
              hashkey TYPE string,
            END OF lty_hash.


    DATA lt_keys TYPE TABLE OF lty_hash.

    DATA(ls_key) = keys[ 1 ].

    lv_file_info = VALUE #( FileId = ls_key-%param-FileId RicefId = ls_key-%param-RicefId ).
    DATA lo_hts_val TYPE REF TO lsc_z_r_hts_validation.
    lsc_z_r_hts_validation=>gv_mode = ls_key-%param-data.
    zcl_mda_htscode_upl=>read_exceldata(
        EXPORTING   iv_file_info = lv_file_info
                    iv_excel_cds = 'Z_I_HTS_VALIDATION_TEMPLATE'
        IMPORTING et_data = lt_excel_uploads ).

    IF lt_excel_uploads IS NOT INITIAL.
      zcl_mda_htscode_upl=>validate_records(
      EXPORTING it_upload = lt_excel_uploads
      IMPORTING es_error_occured = lv_error_occured
                et_return_result = lt_return_result ).

      IF lv_error_occured = abap_false.

            zcl_mda_htscode_upl=>prepare_excel_data(
      CHANGING ct_upload = lt_excel_uploads
       ).

        DATA : lv_index TYPE int4 VALUE 1.

        "generate Hash key
        LOOP AT lt_excel_uploads ASSIGNING FIELD-SYMBOL(<lf_upload>).
          lv_input_string =
 |{ <lf_upload>-L1Hierarchy }{ <lf_upload>-L2Hierarchy }{ <lf_upload>-L3Hierarchy }{ <lf_upload>-L4Hierarchy }| &&
 |{ <lf_upload>-L5Hierarchy }{ <lf_upload>-L6Hierarchy }{ <lf_upload>-L7Hierarchy }{ <lf_upload>-L8Hierarchy }{ <lf_upload>-L9Hierarchy }|.
          TRY.
              cl_abap_message_digest=>calculate_hash_for_char(
                EXPORTING
                  if_algorithm  = 'SHA256'
                  if_data       = lv_input_string
                IMPORTING
                  ef_hashstring = lv_hash_string
              ).
            CATCH cx_abap_message_digest.
              "handle exception
              CONTINUE.
          ENDTRY.
          " Use lv_hash_string in your RAP logic (e.g., store in a field)
          <lf_upload>-HashKey = lv_hash_string.

        ENDLOOP.
        "get existing Data
        lt_keys = VALUE #( FOR ls_r IN lt_excel_uploads ( hashkey = ls_r-HashKey ) ).
        READ ENTITIES OF z_c_hts_validation

          ENTITY HtsValidation
          FIELDS ( HashKey )
          WITH CORRESPONDING #( lt_keys )
          RESULT DATA(lt_existing)
          FAILED  DATA(lt_read_failed)
          REPORTED DATA(lt_read_reported).

        SORT lt_existing BY HashKey.

        LOOP AT lt_excel_uploads ASSIGNING <lf_upload>.

          READ TABLE  lt_existing ASSIGNING FIELD-SYMBOL(<lf_ext_record>) WITH KEY HashKey = <lf_upload>-HashKey BINARY SEARCH.
          IF sy-subrc NE 0 .

            APPEND INITIAL LINE TO lt_hts_data ASSIGNING FIELD-SYMBOL(<lf_create_data>).

            MOVE-CORRESPONDING <lf_upload> TO <lf_create_data>.

            <lf_create_data>-%cid = lv_index.
            <lf_create_data>-%control-HashKey =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L1Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L2Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L3Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L4Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L5Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L6Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L7Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L8Hierarchy =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L9Hierarchy =  if_abap_behv=>mk-on .

            <lf_create_data>-%control-L1HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L2HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L3HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L4HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L5HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L6HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L7HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L8HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-L9HierarchyDesc =  if_abap_behv=>mk-on .

            <lf_create_data>-%control-Ae =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-Sa =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-Kw =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-Qa =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-Bh =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-Om =  if_abap_behv=>mk-on .

            <lf_create_data>-%control-DescEn =  if_abap_behv=>mk-on .
            <lf_create_data>-%control-DescAr =  if_abap_behv=>mk-on .

            <lf_create_data>-%key-HashKey = <lf_upload>-HashKey.
            MOVE-CORRESPONDING <lf_upload> TO <lf_create_data>-%data.
            lv_index = lv_index + 1.

          ELSE.

            APPEND INITIAL LINE TO lt_hts_update_data ASSIGNING FIELD-SYMBOL(<lf_update_data>).
            MOVE-CORRESPONDING <lf_upload> TO <lf_update_data>.


            "<lf_update_data>-%control-HashKey =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L1Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L2Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L3Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L4Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L5Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L6Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L7Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L8Hierarchy =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L9Hierarchy =  if_abap_behv=>mk-on .

            <lf_update_data>-%control-L1HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L2HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L3HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L4HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L5HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L6HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L7HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L8HierarchyDesc =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-L9HierarchyDesc =  if_abap_behv=>mk-on .

            <lf_update_data>-%control-Ae =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-Sa =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-Kw =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-Qa =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-Bh =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-Om =  if_abap_behv=>mk-on .

            <lf_update_data>-%control-DescEn =  if_abap_behv=>mk-on .
            <lf_update_data>-%control-DescAr =  if_abap_behv=>mk-on .

            <lf_update_data>-%control-IsHtsUpdated =  if_abap_behv=>mk-on .

            <lf_update_data>-%key-HashKey = <lf_upload>-HashKey.
            MOVE-CORRESPONDING <lf_upload> TO <lf_update_data>-%data.
            lv_index = lv_index + 1.

          ENDIF.
        ENDLOOP.




        MODIFY ENTITIES OF z_c_hts_validation
         ENTITY HtsValidation
           CREATE FROM lt_hts_data
         REPORTED DATA(lt_reported)
         FAILED DATA(lt_failed).

        MODIFY ENTITIES OF z_c_hts_validation
        ENTITY HtsValidation
          UPDATE FROM lt_hts_update_data
        REPORTED DATA(lt_reported_u)
        FAILED DATA(lt_failed_u).
      ENDIF.

      LOOP AT lt_return_result INTO DATA(ls_return).
        APPEND VALUE #( %cid = ls_key-%cid
                        %param = CORRESPONDING #( ls_return ) ) TO result.
      ENDLOOP.
    ENDIF.

    "Delete File Record
    DATA(lv_sydate) = cl_abap_context_info=>get_system_date( ).

    SELECT fileid, ricefid FROM z_c_ca_file_upload
    WHERE lastchangedby = @sy-uname AND ricefid = 'MDA-E00024'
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

*    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*"initialize job to update HTS codes to SAP
*job_start_info-start_immediately = abap_false.
*get time stamp field data(ls_ts1).
*data(ls_ts2) = cl_abap_tstmp=>add( tstmp = ls_ts1
*                                       secs  =  ).
*job_start_info-timestamp = ls_ts2.
*
*
*        cl_apj_rt_api=>schedule_job( EXPORTING
*                            iv_job_template_name = job_template_name
*                            iv_job_text = |HTS Code update with excel upload|
*                            is_start_info = job_start_info
*
*                            IMPORTING
*                            ev_jobname = job_name
*                            ev_jobcount = job_count
*                        ).




  ENDMETHOD.

ENDCLASS.
