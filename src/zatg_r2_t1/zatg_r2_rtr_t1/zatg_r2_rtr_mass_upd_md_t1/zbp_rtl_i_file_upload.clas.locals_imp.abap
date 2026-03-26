CLASS lhc_zrtl_i_file_upload DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zrtl_i_file_upload RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zrtl_i_file_upload.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zrtl_i_file_upload.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zrtl_i_file_upload.

    METHODS read FOR READ
      IMPORTING keys FOR READ zrtl_i_file_upload RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zrtl_i_file_upload.

    METHODS triggerjob FOR MODIFY
      IMPORTING entities FOR ACTION zrtl_i_file_upload~triggerjob RESULT result.


ENDCLASS.

CLASS lhc_zrtl_i_file_upload IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.

    DATA: lt_data TYPE TABLE FOR UPDATE zrtl_i_file_upload.
    DATA(lt_data_new) = entities.
*Data:ls_reported type TABLE FOR UPDATE.
    LOOP AT lt_data_new ASSIGNING FIELD-SYMBOL(<ls_entities>).
      zcl_rtl_price_plan=>data_validation( EXPORTING iv_base64_string = <ls_entities>-attachment
                                                           iv_process = <ls_entities>-process
                                                           iv_file_id = <ls_entities>-fileid
                                           IMPORTING et_error_log = DATA(lt_err_log)
                                                     es_response = DATA(ls_response) ).

      <ls_entities>-ppid = ls_response-pp_id.
      <ls_entities>-noproductcreated = ls_response-no_of_prod.
      <ls_entities>-markdownname = ls_response-pp_desc.
      <ls_entities>-responseattachment =  ls_response-log.
      <ls_entities>-responseflag =  ls_response-status.



    ENDLOOP.
    IF ls_response-status = 'E'.
      reported-zrtl_i_file_upload = VALUE #( BASE reported-zrtl_i_file_upload FOR ls_row IN lt_err_log
                                  (  %msg  = new_message(
                                        id  = 'E'
                                    number  = '000'
                                        v1  = |{ ls_row-line_no }|
                                        v2  = |>{ ls_row-message }|
                                        v3  = |>{ lt_data_new[ 1 ]-markdownname }|
                                        v4  = |>{ lt_data_new[ 1 ]-responseflag  }|
                                   severity = if_abap_behv_message=>severity-error
                                    )
                                    ) ).
    ELSEIF ls_response-status = 'S'.
      reported-zrtl_i_file_upload = VALUE #( BASE reported-zrtl_i_file_upload FOR ls_data_new IN lt_data_new
                                   (  %msg  = new_message(
                                         id  = 'S'
                                     number  = '000'
                                         v1  = |{ ls_data_new-ppid }|
                                         v2  = |>{ ls_data_new-markdownname }|
                                         v3  = |>{ ls_data_new-noproductcreated }|
                                         v4  = |>{ ls_data_new-responseflag }|
                                    severity = if_abap_behv_message=>severity-success
                                     )
                                     ) ).
    ELSEIF ls_response-status = 'B'.

*      LOOP AT lt_data_new ASSIGNING FIELD-SYMBOL(<ls_entities1>).
*        zcl_rtl_price_plan=>schedule_job( EXPORTING iv_base64_string = <ls_entities1>-attachment
*                                                          iv_process = <ls_entities1>-process ).
*      ENDLOOP.
      reported-zrtl_i_file_upload = VALUE #( BASE reported-zrtl_i_file_upload FOR ls_data_new IN lt_data_new
                                   (  %msg  = new_message(
                                         id  = 'B'
                                     number  = '000'
                                         v1  = |{ 'Background Job is Triggred once it completes you will receieve and email.' }|
*                                      v2  = |>{ ls_data_new-MarkdownName }|
*                                      v3  = |>{ ls_data_new-ResponseFlag }|
*                                      v4  = |>{ ls_data_new-ResponseFlag }|
                                    severity = if_abap_behv_message=>severity-information
                                     )
                                     ) ).


    ENDIF.
  ENDMETHOD.

  METHOD triggerjob.
*    DATA(lt_data_new) = entities.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entities>).
*              ZCL_PP_BG_SCHEDULE=>SCHEDULE_JOB( EXPORTING iv_base64_string = <ls_entities>-
*                                                          iv_process = <ls_entities>-process ).
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zrtl_i_file_upload DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zrtl_i_file_upload IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
