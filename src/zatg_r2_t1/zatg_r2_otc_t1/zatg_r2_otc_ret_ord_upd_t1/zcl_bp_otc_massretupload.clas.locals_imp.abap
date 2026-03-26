CLASS lhc_massretupload DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR massretupload RESULT result.

    METHODS loadexcelcontent_errorlog FOR MODIFY
      IMPORTING keys FOR ACTION massretupload~loadexcelcontent_errorlog.
    METHODS delete_errorlogs FOR MODIFY
      IMPORTING keys FOR ACTION massretupload~delete_errorlogs.

ENDCLASS.

CLASS lhc_massretupload IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD loadexcelcontent_errorlog.
    DATA: lt_errorlog        TYPE TABLE OF zretord_log,
          lt_retord          TYPE TABLE OF zretord,
          lv_file_info       TYPE z_r_ca_file_upload,
          lv_status          TYPE string,
          lv_processmode     TYPE z_i_otc_retord_file_info-processmode,
          lt_retord1         TYPE zcl_otc_ret_ord=>tt_retord,
          lt_create_errorlog TYPE TABLE FOR CREATE z_r_otc_massretupload,
          lt_delete_log      TYPE TABLE FOR DELETE z_r_otc_massretupload.

    lv_file_info = VALUE #( fileid = keys[ 1 ]-%param-file_id ricefid = keys[ 1 ]-%param-ricef_id ).
    lv_processmode = keys[ 1 ]-%param-processmode.

    zcl_otc_ret_ord=>readexceldata( EXPORTING iv_file_info = lv_file_info
                                              entity   = keys[ 1 ]-%param-entity
                                              mode     = keys[ 1 ]-%param-processmode
                                    IMPORTING e_errlog = lt_errorlog
                                              e_retord = lt_retord1 ).

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    LOOP AT lt_errorlog ASSIGNING FIELD-SYMBOL(<lf_log>).
      APPEND VALUE #( vbeln = <lf_log>-vbeln file_id = <lf_log>-file_id ) TO lt_delete_log.

      APPEND INITIAL LINE TO lt_create_errorlog ASSIGNING FIELD-SYMBOL(<lf_create_log>).
      <lf_create_log> = CORRESPONDING #( <lf_log> CHANGING CONTROL ).
      <lf_create_log>-%cid = sy-tabix.
    ENDLOOP.

    "Delete Old Error Log
    MODIFY ENTITIES OF z_r_otc_massretupload IN LOCAL MODE
    ENTITY massretupload
    DELETE FROM lt_delete_log
    FAILED DATA(lt_delete_failed)
    REPORTED DATA(lt_delete_repo).


    "Update Error Log
    MODIFY ENTITIES OF z_r_otc_massretupload IN LOCAL MODE
    ENTITY massretupload
    CREATE FROM lt_create_errorlog
    MAPPED DATA(lt_errorlog_mapped)
    FAILED DATA(lt_errorlog_failed)
    REPORTED DATA(lt_errorlog_reported).

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF lv_processmode = 'F'.
      lv_status = 'PROCESSED'.
    ELSEIF lv_processmode = 'T'.
      lv_status = 'SIMULATED'.
    ENDIF.
    "Update File Record
    MODIFY ENTITIES OF z_c_ca_file_upload
    ENTITY file
    UPDATE FIELDS ( filestatus )
    WITH VALUE #( FOR key IN keys ( fileid = key-%param-file_id
                                    ricefid = key-%param-ricef_id
                                    filestatus = lv_status ) ).

  ENDMETHOD.

  METHOD delete_errorlogs.
    DATA: lv_file_id     TYPE zfileid,
          lt_delete_keys TYPE TABLE FOR DELETE z_r_otc_massretupload.
    lv_file_id = keys[ 1 ]-%param-file_id.

    SELECT vbeln, posnr, file_id FROM z_r_otc_massretupload WHERE file_id = @lv_file_id INTO TABLE @DATA(lt_delete_log).

    IF sy-subrc = 0.
      lt_delete_keys = VALUE #( FOR lv_delete IN lt_delete_log ( vbeln = lv_delete-vbeln posnr = lv_delete-posnr file_id = lv_delete-file_id ) ).

      MODIFY ENTITIES OF z_r_otc_massretupload IN LOCAL MODE
      ENTITY massretupload
      DELETE FROM lt_delete_keys
      FAILED DATA(lt_delete_failed)
      REPORTED DATA(lt_delete_repo).
    ENDIF.
  ENDMETHOD.

ENDCLASS.
